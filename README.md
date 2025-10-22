# About Kipu Bank

## Purpose

A simple bank-like contract where users can:
- Deposit ETH (via deposit(), receive(), or fallback()).
- Withdraw ETH (to themselves or another address) with limits.
- Track deposits/withdrawals via events and counters.


## Key Features

### Security & Checks:
- Reentrancy protection: Uses a nonReentrant modifier (status flag pattern).
- Zero-value checks: Reverts on 0 ETH deposits/withdrawals.

### Withdrawal limits:
- Per-transaction cap (WITHDRAWAL_LIMIT_PER_TX).
- Bank-wide cap (BANK_CAP).

### Zero-address check: 
- Prevents accidental burns in withdrawTo.

### Safe ETH transfer: 
- Uses low-level call with success check (_safeSend).


## About the contract structure

### State Variables:
1. Immutable: BANK_CAP and WITHDRAWAL_LIMIT_PER_TX (set once in constructor).
2. Public: totalDeposited, depositCount, withdrawCount.
3. Private: _vaults (user balances), _status (reentrancy guard).


### Functions:
1. Deposit: deposit() (explicit), receive() (ETH-only), fallback() (catch-all).
2. Withdraw: withdraw() (to sender) or withdrawTo() (to any address).
3. View: vaultBalanceOf(), bankSummary(), _internalVaultOf() (private helper).


### Events:
1. Deposit(who, amount)
2. Withdraw(who, to, amount)


### Gas Optimizations:
1. Uses private for internal functions/variables.
2. Immutable variables for constants.
3. Minimal storage reads/writes.



## Future improvements
- Access Control: Add an owner to update BANK_CAP/WITHDRAWAL_LIMIT_PER_TX (currently immutable).
- ERC-20 Support: Extend to handle tokens (would need SafeERC20).
- Events: Add timestamps for deposits/withdrawals.
- Testing: Edge cases (e.g., max uint256 values, reentrancy attempts).
- Upgradeability: Consider a proxy pattern if future changes are needed.