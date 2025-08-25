// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ERC20TrapResponse {
    address public owner;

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

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    constructor() {
        owner = msg.sender;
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

    function getUnresolvedAlerts() external view returns (AlertRecord[] memory unresolved) {
        uint256 count;
        for (uint256 i = 0; i < alerts.length; i++) {
            if (!alerts[i].resolved) count++;
        }

        unresolved = new AlertRecord[](count);
        uint256 idx;
        for (uint256 i = 0; i < alerts.length; i++) {
            if (!alerts[i].resolved) {
                unresolved[idx] = alerts[i];
                idx++;
            }
        }
    }

    function resolveAlert(uint256 alertId) external onlyOwner {
        require(alertId < alerts.length, "Invalid alert ID");
        alerts[alertId].resolved = true;
    }
}
