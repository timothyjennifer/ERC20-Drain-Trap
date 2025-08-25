// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function allowance(address owner, address spender) external view returns (uint256);
}

contract ERC20DrainTrap is ITrap {
    address public immutable myWallet;

    string constant ALERT_WARNING = "WARNING: Unlimited approval detected!";
    string constant ALERT_DANGER  = "DANGER: Excessive ERC20 approval detected!";
    string constant ALERT_SAFE    = "Safe approval";

    constructor(address _wallet) {
        require(_wallet != address(0), "Invalid wallet");
        myWallet = _wallet;
    }

    function collect() external view override returns (bytes memory) {
        return abi.encode(myWallet, block.timestamp);
    }

    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        if (data.length < 6) {
            return (false, abi.encode("Insufficient data"));
        }

        address tokenAddress = abi.decode(data[0], (address));
        address spender = abi.decode(data[1], (address));
        uint256 approveAmount = abi.decode(data[2], (uint256));
        address walletAddress = abi.decode(data[3], (address));
        uint256 currentBalance = abi.decode(data[4], (uint256));
        uint256 timestamp = abi.decode(data[5], (uint256));

        if (tokenAddress == address(0) || spender == address(0) || walletAddress == address(0)) {
            return (false, abi.encode("Invalid addresses"));
        }

        if (approveAmount >= currentBalance && currentBalance > 0) {
            return (
                true,
                abi.encode(ALERT_DANGER, tokenAddress, spender, approveAmount, currentBalance, timestamp)
            );
        }

        if (approveAmount >= type(uint256).max / 2) {
            return (
                true,
                abi.encode(ALERT_WARNING, tokenAddress, spender, approveAmount, currentBalance, timestamp)
            );
        }

        return (false, abi.encode(ALERT_SAFE));
    }
}
