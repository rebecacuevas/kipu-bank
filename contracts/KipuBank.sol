// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract KipuBank {
    error ErrZeroAmount();
    error ErrExceedsBankCap(uint256 attempted, uint256 bankCap);
    error ErrExceedsWithdrawalLimit(uint256 attempted, uint256 maxPerTx);
    error ErrInsufficientBalance(uint256 available, uint256 requested);
    error ErrTransferFailed(address to, uint256 amount);
    error ErrReentrant();
    error ErrZeroAddress();

    uint256 public immutable BANK_CAP;

    uint256 public immutable WITHDRAWAL_LIMIT_PER_TX;

    uint256 public totalDeposited;

    uint256 public depositCount;

    uint256 public withdrawCount;

    mapping(address => uint256) private _vaults;

    uint256 private _status;
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;

    event Deposit(address indexed who, uint256 amount);

    event Withdraw(address indexed who, address indexed to, uint256 amount);

    modifier nonReentrant() {
        if (_status == _ENTERED) revert ErrReentrant();
        _status = _ENTERED;
        _;
        _status = _NOT_ENTERED;
    }

    modifier notZeroAddress(address account) {
        if (account == address(0)) revert ErrZeroAddress();
        _;
    }


    constructor(uint256 bankCap_to_set, uint256 perTxWithdrawLimit) {
        BANK_CAP = bankCap_to_set;
        WITHDRAWAL_LIMIT_PER_TX = perTxWithdrawLimit;
        _status = _NOT_ENTERED;
    }


    function deposit() external payable nonReentrant {
        uint256 amount = msg.value;
        if (amount == 0) revert ErrZeroAmount();

        uint256 newTotal = totalDeposited + amount;
        if (newTotal > BANK_CAP) revert ErrExceedsBankCap(newTotal, BANK_CAP);

        totalDeposited = newTotal;
        _vaults[msg.sender] += amount;
        depositCount += 1;

        emit Deposit(msg.sender, amount);
    }
    
    function withdraw(uint256 amount) external nonReentrant {
    _withdrawTo(payable(msg.sender), amount);
    }


    function withdrawTo(address payable to, uint256 amount) external nonReentrant notZeroAddress(to) {
        _withdrawTo(to, amount);
    }


    function vaultBalanceOf(address who) external view returns (uint256) {
        return _vaults[who];
    }

    function bankSummary() external view returns (uint256 bankCap, uint256 withdrawLimit, uint256 currentTotal) {
        bankCap = BANK_CAP;
        withdrawLimit = WITHDRAWAL_LIMIT_PER_TX;
        currentTotal = totalDeposited;
    }

    function _withdrawTo(address payable to, uint256 amount) private {
        if (amount == 0) revert ErrZeroAmount();

        if (amount > WITHDRAWAL_LIMIT_PER_TX) revert ErrExceedsWithdrawalLimit(amount, WITHDRAWAL_LIMIT_PER_TX);

        uint256 userBalance = _vaults[msg.sender];

        if (userBalance < amount) revert ErrInsufficientBalance(userBalance, amount);

        _vaults[msg.sender] = userBalance - amount;
        totalDeposited -= amount;
        withdrawCount += 1;

        _safeSend(to, amount);

        emit Withdraw(msg.sender, to, amount);
    }

    function _safeSend(address payable to, uint256 amount) private {
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert ErrTransferFailed(to, amount);
    }

    receive() external payable {
        uint256 amount = msg.value;
        if (amount == 0) revert ErrZeroAmount();

        uint256 newTotal = totalDeposited + amount;
        if (newTotal > BANK_CAP) revert ErrExceedsBankCap(newTotal, BANK_CAP);

        totalDeposited = newTotal;
        _vaults[msg.sender] += amount;
        depositCount += 1;

        emit Deposit(msg.sender, amount);
    }

    fallback() external payable {

        if (msg.value == 0) revert ErrZeroAmount();

        uint256 amount = msg.value;
        uint256 newTotal = totalDeposited + amount;
        if (newTotal > BANK_CAP) revert ErrExceedsBankCap(newTotal, BANK_CAP);

        totalDeposited = newTotal;
        _vaults[msg.sender] += amount;
        depositCount += 1;

        emit Deposit(msg.sender, amount);
    }
    
    function _internalVaultOf(address who) private view returns (uint256) {
        return _vaults[who];
    }
}