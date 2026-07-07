// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract UsageService {
    ServiceWallet public wallet;
    uint256 public pricePerUse;
    
    mapping(address => uint256) public userUsageCount;
    uint256 public totalUses;

    event ServiceUsed(address indexed user, uint256 cost);

    constructor(address payable _walletAddress, uint256 _pricePerUse) {
        wallet = ServiceWallet(_walletAddress);
        pricePerUse = _pricePerUse;
    }

    function setPrice(uint256 _newPrice) external {
        require(msg.sender == wallet.owner(), "Only wallet owner can change price");
        pricePerUse = _newPrice;
    }

    function useService() external payable {
        require(msg.value == pricePerUse, "Incorrect payment amount");

        userUsageCount[msg.sender] += 1;
        totalUses += 1;

        (bool success, ) = address(wallet).call{value: msg.value}("");
        require(success, "Transfer to wallet failed");

        emit ServiceUsed(msg.sender, msg.value);
    }
}

contract ServiceWallet {
    address public owner;

    event Deposit(address indexed sender, uint256 amount);
    event Withdrawal(uint256 amount);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 _amount) external onlyOwner {
        require(address(this).balance >= _amount, "Insufficient balance in wallet");
        
        (bool success, ) = owner.call{value: _amount}("");
        require(success, "Transfer failed.");
        
        emit Withdrawal(_amount);
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}