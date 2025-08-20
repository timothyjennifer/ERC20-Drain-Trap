// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ERC20TrapResponse {
    address public trapContract;
    
    struct AlertRecord {
        string message;
        address token;
        address spender;
        uint256 approveAmount;
        uint256 balance;
        uint256 timestamp;
        bool resolved;
    }
    
    AlertRecord[] public alerts;
    
    event TrapTriggered(
        string message,
        address indexed token,
        address indexed spender,
        uint256 approveAmount,
        uint256 balance,
        uint256 timestamp
    );
    
    constructor() {
        trapContract = msg.sender;
    }
    
    function handleTrapResponse(bool isTriggered, bytes memory responseData) external {
        if (isTriggered) {
            (
                string memory message,
                address token,
                address spender,
                uint256 approveAmount,
                uint256 balance,
                uint256 timestamp
            ) = abi.decode(responseData, (string, address, address, uint256, uint256, uint256));
            
            alerts.push(AlertRecord({
                message: message,
                token: token,
                spender: spender,
                approveAmount: approveAmount,
                balance: balance,
                timestamp: timestamp,
                resolved: false
            }));
            
            emit TrapTriggered(message, token, spender, approveAmount, balance, timestamp);
        }
    }
    
    function getAlertsCount() external view returns (uint256) {
        return alerts.length;
    }
    
    function resolveAlert(uint256 alertId) external {
        require(alertId < alerts.length, "Invalid alert ID");
        alerts[alertId].resolved = true;
    }
}