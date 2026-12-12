// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundMeTest is Test {
    FundMe private fundMe;
    address private owner;
    address private alice = makeAddr("alice");
    address private bob = makeAddr("bob");

    event Funded(address indexed funder, uint256 amount, uint256 timestamp);
    event Withdrawn(address indexed owner, uint256 amount, uint256 timestamp);

    function setUp() public {
        owner = address(this);
        fundMe = new FundMe();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
    }

    function testDeployerIsOwner() public view {
        assertEq(fundMe.owner(), owner);
    }

    function testFundRecordsContributionAndEmitsEvent() public {
        vm.expectEmit(true, false, false, true, address(fundMe));
        emit Funded(alice, 2 ether, block.timestamp);

        vm.prank(alice);
        fundMe.fund{value: 2 ether}();

        assertEq(fundMe.contributions(alice), 2 ether);
        assertEq(address(fundMe).balance, 2 ether);
    }

    function testMultipleContributionsAccumulate() public {
        vm.startPrank(alice);
        fundMe.fund{value: 1 ether}();
        fundMe.fund{value: 3 ether}();
        vm.stopPrank();

        assertEq(fundMe.contributions(alice), 4 ether);
        assertEq(address(fundMe).balance, 4 ether);
    }

    function testDifferentFundersAreTrackedSeparately() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        vm.prank(bob);
        fundMe.fund{value: 2 ether}();

        assertEq(fundMe.contributions(alice), 1 ether);
        assertEq(fundMe.contributions(bob), 2 ether);
    }

    function testReceiveAcceptsDirectTransferAndRecordsIt() public {
        vm.prank(alice);
        (bool success,) = address(fundMe).call{value: 1 ether}("");

        assertTrue(success);
        assertEq(fundMe.contributions(alice), 1 ether);
    }

    function testRejectsZeroContribution() public {
        vm.expectRevert(FundMe.ZeroContribution.selector);
        fundMe.fund();
    }

    function testNonOwnerCannotWithdraw() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();

        vm.expectRevert(abi.encodeWithSelector(FundMe.NotOwner.selector, alice));
        vm.prank(alice);
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 1 ether);
    }

    function testOwnerWithdrawsEntireBalanceAndEmitsEvent() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        vm.prank(bob);
        fundMe.fund{value: 2 ether}();
        uint256 ownerBalanceBefore = owner.balance;
        uint256 total = address(fundMe).balance;

        vm.expectEmit(true, false, false, true, address(fundMe));
        emit Withdrawn(owner, total, block.timestamp);
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(owner.balance, ownerBalanceBefore + total);
        assertEq(fundMe.contributions(alice), 1 ether);
        assertEq(fundMe.contributions(bob), 2 ether);
    }

    function testCannotWithdrawWhenEmpty() public {
        vm.expectRevert(FundMe.NothingToWithdraw.selector);
        fundMe.withdraw();
    }

    function testCanFundAndWithdrawAgain() public {
        vm.prank(alice);
        fundMe.fund{value: 1 ether}();
        fundMe.withdraw();

        vm.prank(bob);
        fundMe.fund{value: 2 ether}();
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(fundMe.contributions(bob), 2 ether);
    }
    receive() external payable {}
}
