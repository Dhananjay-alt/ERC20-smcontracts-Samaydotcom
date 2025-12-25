//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import { Test } from "forge-std/Test.sol";  
import { DeployElonToken } from "../script/DeployElonToken.s.sol";
import { ElonToken } from "../src/ElonToken.sol";

contract ElonTokenTest is Test {
    ElonToken public elonToken;
    DeployElonToken public deployer;

    address bob = makeAddr("bob");
    address alice = makeAddr("alice");
    address charlie = makeAddr("charlie");
    
    uint256 constant STARTING_BALANCE = 100 ether;
    uint256 constant INITIAL_SUPPLY = 1000 ether;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    function setUp() public {
        deployer = new DeployElonToken();
        elonToken = deployer.run();
        
        // Transfer tokens to bob for testing
        vm.prank(msg.sender);
        elonToken.transfer(bob, STARTING_BALANCE);
    }

    /* ========== DEPLOYMENT TESTS ========== */

    function testTokenHasCorrectName() public view {
        assertEq(elonToken.name(), "Elon Time");
    }

    function testTokenHasCorrectSymbol() public view {
        assertEq(elonToken.symbol(), "EMT");
    }

    function testTokenHasCorrectDecimals() public view {
        assertEq(elonToken.decimals(), 18);
    }

    function testInitialSupply() public view {
        assertEq(elonToken.totalSupply(), INITIAL_SUPPLY);
    }

    function testDeployerGetsInitialSupply() public view {
        assertEq(elonToken.balanceOf(msg.sender), INITIAL_SUPPLY - STARTING_BALANCE);
    }

    /* ========== BALANCE TESTS ========== */

    function testBobBalance() public view {
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE);
    }

    function testAliceBalanceIsZero() public view {
        assertEq(elonToken.balanceOf(alice), 0);
    }

    /* ========== TRANSFER TESTS ========== */

    function testTransfer() public {
        uint256 amount = 10 ether;
        
        vm.prank(bob);
        bool success = elonToken.transfer(alice, amount);
        
        assertTrue(success);
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE - amount);
        assertEq(elonToken.balanceOf(alice), amount);
    }

    function testTransferEmitsEvent() public {
        uint256 amount = 10 ether;
        
        vm.expectEmit(true, true, false, true);
        emit Transfer(bob, alice, amount);
        
        vm.prank(bob);
        elonToken.transfer(alice, amount);
    }

    function testTransferToZeroAddress() public {
        vm.prank(bob);
        vm.expectRevert();
        elonToken.transfer(address(0), 10 ether);
    }

    function testTransferWithInsufficientBalance() public {
        vm.prank(bob);
        vm.expectRevert();
        elonToken.transfer(alice, STARTING_BALANCE + 1);
    }

    function testTransferZeroAmount() public {
        vm.prank(bob);
        bool success = elonToken.transfer(alice, 0);
        
        assertTrue(success);
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE);
        assertEq(elonToken.balanceOf(alice), 0);
    }

    function testTransferEntireBalance() public {
        vm.prank(bob);
        elonToken.transfer(alice, STARTING_BALANCE);
        
        assertEq(elonToken.balanceOf(bob), 0);
        assertEq(elonToken.balanceOf(alice), STARTING_BALANCE);
    }

    /* ========== APPROVAL TESTS ========== */

    function testApprove() public {
        uint256 amount = 50 ether;
        
        vm.prank(bob);
        bool success = elonToken.approve(alice, amount);
        
        assertTrue(success);
        assertEq(elonToken.allowance(bob, alice), amount);
    }

    function testApproveEmitsEvent() public {
        uint256 amount = 50 ether;
        
        vm.expectEmit(true, true, false, true);
        emit Approval(bob, alice, amount);
        
        vm.prank(bob);
        elonToken.approve(alice, amount);
    }

    function testApproveZeroAddress() public {
        vm.prank(bob);
        vm.expectRevert();
        elonToken.approve(address(0), 50 ether);
    }

    function testApproveOverwritesPreviousAllowance() public {
        vm.startPrank(bob);
        elonToken.approve(alice, 50 ether);
        elonToken.approve(alice, 100 ether);
        vm.stopPrank();
        
        assertEq(elonToken.allowance(bob, alice), 100 ether);
    }

    /* ========== TRANSFER FROM TESTS ========== */

    function testTransferFrom() public {
        uint256 amount = 50 ether;
        
        // Bob approves Alice to spend tokens
        vm.prank(bob);
        elonToken.approve(alice, amount);
        
        // Alice transfers tokens from Bob to Charlie
        vm.prank(alice);
        bool success = elonToken.transferFrom(bob, charlie, amount);
        
        assertTrue(success);
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE - amount);
        assertEq(elonToken.balanceOf(charlie), amount);
        assertEq(elonToken.allowance(bob, alice), 0);
    }

    function testTransferFromEmitsEvent() public {
        uint256 amount = 50 ether;
        
        vm.prank(bob);
        elonToken.approve(alice, amount);
        
        vm.expectEmit(true, true, false, true);
        emit Transfer(bob, charlie, amount);
        
        vm.prank(alice);
        elonToken.transferFrom(bob, charlie, amount);
    }

    function testTransferFromWithoutApproval() public {
        vm.prank(alice);
        vm.expectRevert();
        elonToken.transferFrom(bob, charlie, 10 ether);
    }

    function testTransferFromInsufficientAllowance() public {
        vm.prank(bob);
        elonToken.approve(alice, 10 ether);
        
        vm.prank(alice);
        vm.expectRevert();
        elonToken.transferFrom(bob, charlie, 20 ether);
    }

    function testTransferFromInsufficientBalance() public {
        vm.prank(bob);
        elonToken.approve(alice, STARTING_BALANCE + 1);
        
        vm.prank(alice);
        vm.expectRevert();
        elonToken.transferFrom(bob, charlie, STARTING_BALANCE + 1);
    }

    function testTransferFromToZeroAddress() public {
        vm.prank(bob);
        elonToken.approve(alice, 50 ether);
        
        vm.prank(alice);
        vm.expectRevert();
        elonToken.transferFrom(bob, address(0), 50 ether);
    }

    function testTransferFromPartialAllowance() public {
        uint256 allowance = 100 ether;
        uint256 transferAmount = 30 ether;
        
        vm.prank(bob);
        elonToken.approve(alice, allowance);
        
        vm.prank(alice);
        elonToken.transferFrom(bob, charlie, transferAmount);
        
        assertEq(elonToken.allowance(bob, alice), allowance - transferAmount);
    }

    /* ========== FUZZ TESTS ========== */

    function testFuzzTransfer(uint256 amount) public {
        amount = bound(amount, 0, STARTING_BALANCE);
        
        vm.prank(bob);
        elonToken.transfer(alice, amount);
        
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE - amount);
        assertEq(elonToken.balanceOf(alice), amount);
    }

    function testFuzzApprove(uint256 amount) public {
        vm.prank(bob);
        elonToken.approve(alice, amount);
        
        assertEq(elonToken.allowance(bob, alice), amount);
    }

    function testFuzzTransferFrom(uint256 amount) public {
        amount = bound(amount, 0, STARTING_BALANCE);
        
        vm.prank(bob);
        elonToken.approve(alice, amount);
        
        vm.prank(alice);
        elonToken.transferFrom(bob, charlie, amount);
        
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE - amount);
        assertEq(elonToken.balanceOf(charlie), amount);
    }

    /* ========== INVARIANT TESTS ========== */

    function testTotalSupplyRemainsConstant() public {
        uint256 initialTotalSupply = elonToken.totalSupply();
        
        vm.prank(bob);
        elonToken.transfer(alice, 50 ether);
        
        vm.prank(alice);
        elonToken.transfer(charlie, 25 ether);
        
        assertEq(elonToken.totalSupply(), initialTotalSupply);
    }

    function testSumOfBalancesEqualsTotalSupply() public view {
        uint256 totalBalance = elonToken.balanceOf(msg.sender) + 
                               elonToken.balanceOf(bob) + 
                               elonToken.balanceOf(alice) + 
                               elonToken.balanceOf(charlie);
        
        assertEq(totalBalance, elonToken.totalSupply());
    }

    /* ========== EDGE CASE TESTS ========== */

    function testMultipleTransfers() public {
        vm.startPrank(bob);
        elonToken.transfer(alice, 20 ether);
        elonToken.transfer(charlie, 30 ether);
        vm.stopPrank();
        
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE - 50 ether);
        assertEq(elonToken.balanceOf(alice), 20 ether);
        assertEq(elonToken.balanceOf(charlie), 30 ether);
    }

    function testSelfTransfer() public {
        uint256 bobBalanceBefore = elonToken.balanceOf(bob);
        
        vm.prank(bob);
        elonToken.transfer(bob, 10 ether);
        
        assertEq(elonToken.balanceOf(bob), bobBalanceBefore);
    }

    function testApproveAndTransferFromChain() public {
        // Bob approves Alice
        vm.prank(bob);
        elonToken.approve(alice, 50 ether);
        
        // Alice transfers part to Charlie
        vm.prank(alice);
        elonToken.transferFrom(bob, charlie, 30 ether);
        
        // Alice can still use remaining allowance
        vm.prank(alice);
        elonToken.transferFrom(bob, alice, 20 ether);
        
        assertEq(elonToken.balanceOf(bob), STARTING_BALANCE - 50 ether);
        assertEq(elonToken.balanceOf(charlie), 30 ether);
        assertEq(elonToken.balanceOf(alice), 20 ether);
        assertEq(elonToken.allowance(bob, alice), 0);
    }
}