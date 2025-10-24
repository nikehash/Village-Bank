;; Village Bank - Microloan Fund Contract
;; Peer-to-peer microloans with automatic repayment tracking and credit scoring

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-active-loan (err u104))
(define-constant err-loan-overdue (err u105))
(define-constant err-insufficient-funds (err u106))
(define-constant err-poor-credit (err u107))

;; Data Variables
(define-data-var loan-counter uint u0)
(define-data-var fund-balance uint u0)
(define-data-var total-disbursed uint u0)
(define-data-var total-repaid uint u0)
(define-data-var min-credit-score uint u300) ;; Out of 1000

;; Data Maps
(define-map loans
    uint
    {
        borrower: principal,
        amount: uint,
        interest-rate: uint,
        total-due: uint,
        amount-repaid: uint,
        disbursed-at: uint,
        due-date: uint,
        status: (string-ascii 16),
        purpose: (string-ascii 128)
    }
)

(define-map borrower-profiles
    principal
    {
        credit-score: uint,
        total-borrowed: uint,
        total-repaid: uint,
        active-loans: uint,
        completed-loans: uint,
        defaulted-loans: uint,
        last-loan: uint
    }
)

(define-map repayments
    {loan-id: uint, payment-number: uint}
    {
        amount: uint,
        paid-at: uint,
        remaining-balance: uint
    }
)

(define-map lenders
    principal
    {
        total-funded: uint,
        total-returned: uint,
        active-investments: uint,
        earnings: uint
    }
)

(define-map loan-collateral
    uint
    {
        collateral-type: (string-ascii 64),
        collateral-value: uint,
        description: (string-utf8 256)
    }
)

(define-map borrower-loans
    principal
    (list 20 uint)
)

;; Read-Only Functions
(define-read-only (get-loan (loan-id uint))
    (map-get? loans loan-id)
)

(define-read-only (get-borrower-profile (borrower principal))
    (map-get? borrower-profiles borrower)
)

(define-read-only (get-repayment (loan-id uint) (payment-number uint))
    (map-get? repayments {loan-id: loan-id, payment-number: payment-number})
)

(define-read-only (get-lender (lender principal))
    (map-get? lenders lender)
)

(define-read-only (get-collateral (loan-id uint))
    (map-get? loan-collateral loan-id)
)

(define-read-only (get-borrower-loans (borrower principal))
    (default-to (list) (map-get? borrower-loans borrower))
)

(define-read-only (get-fund-balance)
    (var-get fund-balance)
)

(define-read-only (calculate-interest (amount uint) (rate uint) (duration uint))
    (ok (/ (* (* amount rate) duration) u36500))
)

(define-read-only (is-eligible (borrower principal))
    (match (get-borrower-profile borrower)
        profile (ok (and 
            (is-eq (get active-loans profile) u0)
            (>= (get credit-score profile) (var-get min-credit-score))
        ))
        (ok true)
    )
)

;; Private Functions
(define-private (add-to-borrower-loans (borrower principal) (loan-id uint))
    (let ((current-list (default-to (list) (map-get? borrower-loans borrower))))
        (map-set borrower-loans borrower 
            (unwrap-panic (as-max-len? (append current-list loan-id) u20))
        )
    )
)

(define-private (calculate-credit-score (profile (tuple (credit-score uint) (total-borrowed uint) (total-repaid uint) (active-loans uint) (completed-loans uint) (defaulted-loans uint) (last-loan uint))))
    (let (
        (repayment-ratio (if (> (get total-borrowed profile) u0)
            (/ (* (get total-repaid profile) u1000) (get total-borrowed profile))
            u1000
        ))
        (default-penalty (* (get defaulted-loans profile) u100))
        (completion-bonus (* (get completed-loans profile) u20))
    )
        (if (> (+ repayment-ratio completion-bonus) default-penalty)
            (- (+ repayment-ratio completion-bonus) default-penalty)
            u0
        )
    )
)

;; Public Functions
(define-public (deposit-to-fund (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        
        (match (get-lender tx-sender)
            lender-data (map-set lenders tx-sender
                (merge lender-data {
                    total-funded: (+ (get total-funded lender-data) amount)
                })
            )
            (map-set lenders tx-sender {
                total-funded: amount,
                total-returned: u0,
                active-investments: u0,
                earnings: u0
            })
        )
        
        (var-set fund-balance (+ (var-get fund-balance) amount))
        
        (ok true)
    )
)

(define-public (request-loan 
    (amount uint) 
    (duration uint) 
    (purpose (string-ascii 128))
    (collateral-type (string-ascii 64))
    (collateral-value uint)
    (collateral-description (string-utf8 256))
)
    (let (
        (loan-id (+ (var-get loan-counter) u1))
        (interest-rate u15) ;; 15% annual
        (interest (unwrap! (calculate-interest amount interest-rate duration) err-invalid-amount))
        (total-due (+ amount interest))
        (profile (default-to 
            {credit-score: u500, total-borrowed: u0, total-repaid: u0, 
             active-loans: u0, completed-loans: u0, defaulted-loans: u0, last-loan: u0}
            (get-borrower-profile tx-sender)
        ))
    )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount (var-get fund-balance)) err-insufficient-funds)
        (asserts! (unwrap! (is-eligible tx-sender) err-poor-credit) err-active-loan)
        (asserts! (> duration u0) err-invalid-amount)
        
        (map-set loans loan-id {
            borrower: tx-sender,
            amount: amount,
            interest-rate: interest-rate,
            total-due: total-due,
            amount-repaid: u0,
            disbursed-at: stacks-block-height,
            due-date: (+ stacks-block-height duration),
            status: "active",
            purpose: purpose
        })
        
        (map-set loan-collateral loan-id {
            collateral-type: collateral-type,
            collateral-value: collateral-value,
            description: collateral-description
        })
        
        (map-set borrower-profiles tx-sender
            (merge profile {
                total-borrowed: (+ (get total-borrowed profile) amount),
                active-loans: (+ (get active-loans profile) u1),
                last-loan: loan-id
            })
        )
        
        (add-to-borrower-loans tx-sender loan-id)
        (var-set fund-balance (- (var-get fund-balance) amount))
        (var-set total-disbursed (+ (var-get total-disbursed) amount))
        (var-set loan-counter loan-id)
        
        (ok {
            loan-id: loan-id,
            amount: amount,
            total-due: total-due,
            due-date: (+ stacks-block-height duration)
        })
    )
)

(define-public (make-repayment (loan-id uint) (amount uint))
    (let (
        (loan (unwrap! (get-loan loan-id) err-not-found))
        (profile (unwrap! (get-borrower-profile (get borrower loan)) err-not-found))
        (remaining (- (get total-due loan) (get amount-repaid loan)))
    )
        (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
        (asserts! (is-eq (get status loan) "active") err-not-found)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount remaining) err-invalid-amount)
        
        (let ((new-repaid (+ (get amount-repaid loan) amount)))
            (map-set loans loan-id
                (merge loan {
                    amount-repaid: new-repaid,
                    status: (if (>= new-repaid (get total-due loan)) "completed" "active")
                })
            )
            
            (map-set borrower-profiles (get borrower loan)
                (merge profile {
                    total-repaid: (+ (get total-repaid profile) amount),
                    active-loans: (if (>= new-repaid (get total-due loan)) 
                        (- (get active-loans profile) u1) 
                        (get active-loans profile)
                    ),
                    completed-loans: (if (>= new-repaid (get total-due loan)) 
                        (+ (get completed-loans profile) u1) 
                        (get completed-loans profile)
                    )
                })
            )
            
            (let ((updated-profile (unwrap! (get-borrower-profile (get borrower loan)) err-not-found)))
                (map-set borrower-profiles (get borrower loan)
                    (merge updated-profile {
                        credit-score: (calculate-credit-score updated-profile)
                    })
                )
            )
        )
        
        (var-set fund-balance (+ (var-get fund-balance) amount))
        (var-set total-repaid (+ (var-get total-repaid) amount))
        
        (ok true)
    )
)

(define-public (mark-default (loan-id uint))
    (let (
        (loan (unwrap! (get-loan loan-id) err-not-found))
        (profile (unwrap! (get-borrower-profile (get borrower loan)) err-not-found))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status loan) "active") err-not-found)
        (asserts! (> stacks-block-height (get due-date loan)) err-loan-overdue)
        
        (map-set loans loan-id
            (merge loan {status: "defaulted"})
        )
        
        (map-set borrower-profiles (get borrower loan)
            (merge profile {
                defaulted-loans: (+ (get defaulted-loans profile) u1),
                active-loans: (- (get active-loans profile) u1)
            })
        )
        
        (let ((updated-profile (unwrap! (get-borrower-profile (get borrower loan)) err-not-found)))
            (map-set borrower-profiles (get borrower loan)
                (merge updated-profile {
                    credit-score: (calculate-credit-score updated-profile)
                })
            )
        )
        
        (ok true)
    )
)

(define-public (withdraw-earnings (amount uint))
    (let ((lender-data (unwrap! (get-lender tx-sender) err-not-found)))
        (asserts! (<= amount (get earnings lender-data)) err-insufficient-funds)
        
        (map-set lenders tx-sender
            (merge lender-data {
                earnings: (- (get earnings lender-data) amount),
                total-returned: (+ (get total-returned lender-data) amount)
            })
        )
        
        (ok amount)
    )
)

(define-public (update-min-credit-score (new-score uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-score u1000) err-invalid-amount)
        (var-set min-credit-score new-score)
        (ok true)
    )
)

(define-public (extend-loan (loan-id uint) (additional-duration uint))
    (let ((loan (unwrap! (get-loan loan-id) err-not-found)))
        (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
        (asserts! (is-eq (get status loan) "active") err-not-found)
        (asserts! (> additional-duration u0) err-invalid-amount)
        
        (map-set loans loan-id
            (merge loan {
                due-date: (+ (get due-date loan) additional-duration)
            })
        )
        
        (ok true)
    )
)