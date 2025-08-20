// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/ERC20DrainTrap.sol";
import "../src/ERC20TrapResponse.sol";

contract ERC20DrainTrapTest is Test {
    ERC20DrainTrap public trap;
    ERC20TrapResponse public response;
    
    address constant TEST_WALLET = 0xabCDEF1234567890ABcDEF1234567890aBCDeF12;
    address constant TEST_TOKEN = 0xA0B86a33e6411c25BdfFb6ad81F2b3A1Fd12c5c7;
    address constant TEST_SPENDER = 0x1234567890123456789012345678901234567890;
    
    function setUp() public {
        trap = new ERC20DrainTrap();
        response = new ERC20TrapResponse();
    }
    
    function testConstructor() public {
        assertEq(trap.myWallet(), TEST_WALLET);
    }
    
    function testCollect() public {
        bytes memory data = trap.collect();
        (address wallet, uint256 timestamp) = abi.decode(data, (address, uint256));
        
        assertEq(wallet, TEST_WALLET);
        assertGt(timestamp, 0);
    }
    
    function testShouldRespondInsufficientData() public {
        bytes[] memory data = new bytes[](3);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertFalse(triggered);
        string memory message = abi.decode(result, (string));
        assertEq(message, "Insufficient data");
    }
    
    function testShouldRespondInvalidAddresses() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(address(0));
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(1000e18);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(500e18);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertFalse(triggered);
        string memory message = abi.decode(result, (string));
        assertEq(message, "Invalid addresses");
    }
    
    function testShouldRespondSafeApproval() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(100e18);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(1000e18);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertFalse(triggered);
        string memory message = abi.decode(result, (string));
        assertEq(message, "Safe approval");
    }
    
    function testShouldRespondExcessiveApproval() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(1000e18);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(500e18);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertTrue(triggered);
        (
            string memory message,
            address token,
            address spender,
            uint256 approveAmount,
            uint256 balance,
            uint256 timestamp
        ) = abi.decode(result, (string, address, address, uint256, uint256, uint256));
        
        assertEq(message, "DANGER: Excessive ERC20 approval detected!");
        assertEq(token, TEST_TOKEN);
        assertEq(spender, TEST_SPENDER);
        assertEq(approveAmount, 1000e18);
        assertEq(balance, 500e18);
        assertGt(timestamp, 0);
    }
    
    function testShouldRespondUnlimitedApproval() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(type(uint256).max);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(0);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertTrue(triggered);
        (
            string memory message,
            address token,
            address spender,
            uint256 approveAmount,
            uint256 balance,
            uint256 timestamp
        ) = abi.decode(result, (string, address, address, uint256, uint256, uint256));
        
        assertEq(message, "WARNING: Unlimited approval detected!");
        assertEq(token, TEST_TOKEN);
        assertEq(spender, TEST_SPENDER);
        assertEq(approveAmount, type(uint256).max);
        assertEq(balance, 0);
        assertGt(timestamp, 0);
    }
    
    function testShouldRespondUnlimitedApprovalWithBalance() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(type(uint256).max);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(1000e18);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertTrue(triggered);
        (string memory message,,,,,) = abi.decode(result, (string, address, address, uint256, uint256, uint256));
        
        assertEq(message, "DANGER: Excessive ERC20 approval detected!");
    }
    
    function testShouldRespondExactBalanceApproval() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(1000e18);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(1000e18);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertTrue(triggered);
        (string memory message,,,,,) = abi.decode(result, (string, address, address, uint256, uint256, uint256));
        assertEq(message, "DANGER: Excessive ERC20 approval detected!");
    }
    
    function testShouldRespondZeroBalance() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(1000e18);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(0);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        
        assertFalse(triggered);
        string memory message = abi.decode(result, (string));
        assertEq(message, "Safe approval");
    }
    
    function testResponseConstructor() public {
        assertEq(response.trapContract(), address(this));
        assertEq(response.getAlertsCount(), 0);
    }
    
    function testHandleTrapResponseNotTriggered() public {
        bytes memory responseData = abi.encode("Safe approval");
        
        response.handleTrapResponse(false, responseData);
        
        assertEq(response.getAlertsCount(), 0);
    }
    
    function testHandleTrapResponseTriggered() public {
        bytes memory responseData = abi.encode(
            "DANGER: Excessive ERC20 approval detected!",
            TEST_TOKEN,
            TEST_SPENDER,
            1000e18,
            500e18,
            block.timestamp
        );
        
        vm.expectEmit(true, true, false, true);
        emit ERC20TrapResponse.TrapTriggered(
            "DANGER: Excessive ERC20 approval detected!",
            TEST_TOKEN,
            TEST_SPENDER,
            1000e18,
            500e18,
            block.timestamp
        );
        
        response.handleTrapResponse(true, responseData);
        
        assertEq(response.getAlertsCount(), 1);
        
        (
            string memory message,
            address token,
            address spender,
            uint256 approveAmount,
            uint256 balance,
            uint256 timestamp,
            bool resolved
        ) = response.alerts(0);
        
        assertEq(message, "DANGER: Excessive ERC20 approval detected!");
        assertEq(token, TEST_TOKEN);
        assertEq(spender, TEST_SPENDER);
        assertEq(approveAmount, 1000e18);
        assertEq(balance, 500e18);
        assertGt(timestamp, 0);
        assertFalse(resolved);
    }
    
    function testResolveAlert() public {
        bytes memory responseData = abi.encode(
            "DANGER: Excessive ERC20 approval detected!",
            TEST_TOKEN,
            TEST_SPENDER,
            1000e18,
            500e18,
            block.timestamp
        );
        
        response.handleTrapResponse(true, responseData);
        assertEq(response.getAlertsCount(), 1);
        
        response.resolveAlert(0);
        
        (,,,,,,bool resolved) = response.alerts(0);
        assertTrue(resolved);
    }
    
    function testResolveAlertInvalidId() public {
        vm.expectRevert("Invalid alert ID");
        response.resolveAlert(0);
    }
    
    function testFullTrapFlow() public {
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(2000e18);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(1000e18);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered, bytes memory result) = trap.shouldRespond(data);
        assertTrue(triggered);
        
        response.handleTrapResponse(triggered, result);
        assertEq(response.getAlertsCount(), 1);
        
        (
            string memory message,
            address token,
            address spender,
            uint256 approveAmount,
            uint256 balance,
            ,
            bool resolved
        ) = response.alerts(0);
        
        assertEq(message, "DANGER: Excessive ERC20 approval detected!");
        assertEq(token, TEST_TOKEN);
        assertEq(spender, TEST_SPENDER);
        assertEq(approveAmount, 2000e18);
        assertEq(balance, 1000e18);
        assertFalse(resolved);
    }
    
    function testFuzzApprovalAmounts(uint256 approveAmount, uint256 balance) public {
        vm.assume(balance > 0);
        vm.assume(approveAmount < type(uint256).max / 2);
        
        bytes[] memory data = new bytes[](6);
        data[0] = abi.encode(TEST_TOKEN);
        data[1] = abi.encode(TEST_SPENDER);
        data[2] = abi.encode(approveAmount);
        data[3] = abi.encode(TEST_WALLET);
        data[4] = abi.encode(balance);
        data[5] = abi.encode(block.timestamp);
        
        (bool triggered,) = trap.shouldRespond(data);
        
        if (approveAmount >= balance) {
            assertTrue(triggered, "Should trigger when approve >= balance");
        } else {
            assertFalse(triggered, "Should not trigger when approve < balance");
        }
    }
}