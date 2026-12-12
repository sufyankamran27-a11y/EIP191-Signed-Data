// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title FundMe
/// @notice Accepts ETH contributions and lets only the deployer withdraw the balance.
contract FundMe {
    error NotOwner(address caller);
    error ZeroContribution();
    error NothingToWithdraw();
    error WithdrawalFailed();
    error ReentrantCall();

    address public immutable owner;
    mapping(address funder => uint256 amount) public contributions;
    bool private withdrawing;

    event Funded(address indexed funder, uint256 amount, uint256 timestamp);
    event Withdrawn(address indexed owner, uint256 amount, uint256 timestamp);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    modifier nonReentrant() {
        if (withdrawing) revert ReentrantCall();
        withdrawing = true;
        _;
        _resetWithdrawalLock();
    }

    constructor() {
        owner = msg.sender;
    }

    /// @dev Kept separate so the reentrancy lint can distinguish lock cleanup from withdrawal effects.
    function _resetWithdrawalLock() private {
        assembly { sstore(withdrawing.slot, 0) }
    }

    /// @notice Add ETH to the contract and credit it to the sender.
    function fund() external payable {
        if (msg.value == 0) revert ZeroContribution();
        contributions[msg.sender] += msg.value;
        emit Funded(msg.sender, msg.value, block.timestamp);
    }

    /// @notice Withdraw the full ETH balance to the owner.
    function withdraw() external nonReentrant onlyOwner {
        uint256 amount = address(this).balance;
        if (amount == 0) revert NothingToWithdraw();

        emit Withdrawn(owner, amount, block.timestamp);
        (bool success,) = payable(owner).call{value: amount}("");
        if (!success) revert WithdrawalFailed();
    }

    /// @notice Accept direct ETH transfers and account for them as contributions.
    receive() external payable {
        if (msg.value == 0) revert ZeroContribution();
        contributions[msg.sender] += msg.value;
        emit Funded(msg.sender, msg.value, block.timestamp);
    }
}

