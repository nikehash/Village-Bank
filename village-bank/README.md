# Village Bank

Peer-to-peer microloans with automatic credit scoring and repayment tracking.

## What It Does

Village Bank enables small-scale lending for individuals who need microloans for business, education, or emergencies. The platform tracks credit scores automatically based on repayment history and manages a community lending pool.

## Key Features

- **Community Lending Pool**: Lenders deposit funds for distribution
- **Automatic Credit Scoring**: 0-1000 score based on repayment history
- **Collateral Tracking**: Record and manage loan collateral
- **Interest Calculation**: 15% annual interest with duration-based calculation
- **Repayment Tracking**: Partial payments accepted, automatic status updates
- **Default Management**: Mark overdue loans as defaulted

## How It Works

**For Lenders:**
1. Deposit funds to lending pool
2. Funds automatically distributed to qualified borrowers
3. Earn returns from interest payments
4. Withdraw earnings anytime

**For Borrowers:**
1. Request loan with purpose and collateral details
2. Get approved if credit score ≥ 300 and no active loans
3. Receive funds instantly
4. Make repayments (partial or full)
5. Build credit score with on-time payments

## Core Functions

**Lending Pool:**
- `deposit-to-fund` - Add funds to lending pool
- `withdraw-earnings` - Claim interest earnings

**Borrowing:**
- `request-loan` - Apply for microloan with collateral
- `make-repayment` - Repay loan (full or partial)
- `extend-loan` - Request loan extension

**Management:**
- `mark-default` - Flag overdue loans (admin)
- `update-min-credit-score` - Adjust eligibility threshold

## Credit Scoring

**Formula:**
- Base: Repayment ratio × 1000
- Bonus: +20 points per completed loan
- Penalty: -100 points per default

**Score Ranges:**
- 700-1000: Excellent
- 500-699: Good
- 300-499: Fair (minimum for eligibility)
- 0-299: Poor (not eligible)

**Example:**
```
Total Borrowed: 1000 STX
Total Repaid: 950 STX
Completed Loans: 3
Defaulted Loans: 0

Score = (950/1000 × 1000) + (3 × 20) = 950 + 60 = 1010 → Capped at 1000
```

## Interest Calculation

**Formula:** (Amount × Rate × Duration) / 36,500

**Example:**
- Amount: 100 STX
- Rate: 15% annual
- Duration: 365 blocks (~2.5 days)
- Interest: (100 × 15 × 365) / 36,500 = 15 STX
- Total Due: 115 STX

## Loan Process

1. **Application**
   - Specify amount, duration, purpose
   - Provide collateral details
   - System checks eligibility

2. **Approval**
   - Credit score ≥ 300
   - No active loans
   - Sufficient pool balance

3. **Disbursement**
   - Funds transferred instantly
   - Loan marked as active
   - Credit profile updated

4. **Repayment**
   - Make payments anytime
   - Partial payments accepted
   - Status auto-updates when completed

## Collateral Types

- Property (land, house)
- Vehicles (car, motorcycle)
- Equipment (tools, machinery)
- Inventory (goods, stock)
- Jewelry/valuables
- Savings/deposits

## Use Cases

**Business:**
- Inventory purchase
- Equipment upgrades
- Working capital
- Business expansion

**Education:**
- School fees
- Training courses
- Books and materials
- Student expenses

**Emergency:**
- Medical bills
- Home repairs
- Family emergencies
- Unexpected costs

**Agriculture:**
- Seeds and fertilizer
- Farm equipment
- Livestock purchase
- Irrigation systems

## Data Tracked

**Per Loan:**
- Borrower, amount, interest rate
- Total due vs amount repaid
- Disbursement and due dates
- Status (active/completed/defaulted)
- Purpose and collateral details

**Per Borrower:**
- Credit score (0-1000)
- Total borrowed/repaid
- Active/completed/defaulted loan counts
- Loan history

**Per Lender:**
- Total funded
- Total returned with interest
- Active investments
- Earnings available

## Security Features

- Eligibility checks before disbursement
- Credit score requirements
- One active loan per borrower
- Collateral documentation
- Admin-only default marking
- Balance validation

## Benefits

**For Borrowers:**
- Access to capital without traditional banks
- Build credit history
- Flexible repayment
- Lower barriers to entry

**For Lenders:**
- Earn interest on deposits
- Support community development
- Transparent tracking
- Diversified risk

**For Communities:**
- Financial inclusion
- Economic empowerment
- Wealth circulation
- Social impact

## Example Loan
```
Borrower: Small business owner
Amount: 50 STX
Duration: 730 blocks (~5 days)
Purpose: "Inventory restock"
Collateral: Business equipment worth 75 STX

Interest: (50 × 15 × 730) / 36,500 = 15 STX
Total Due: 65 STX
Monthly Payment: ~13 STX × 5 payments