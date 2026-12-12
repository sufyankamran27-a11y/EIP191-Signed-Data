// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {CounterV1} from "../src/CounterV1.sol";
import {CounterV2} from "../src/CounterV2.sol";

contract CounterTest is Test {
    CounterV1 internal counter;
    address internal owner;
    address internal alice = makeAddr("alice");

    function setUp() public {
        CounterV1 implementation = new CounterV1();
        ERC1967Proxy proxy = new ERC1967Proxy(
            address(implementation), abi.encodeCall(CounterV1.initialize, ())
        );
        counter = CounterV1(address(proxy));
        // Ownership is the initializer caller, which is the test contract here.
        owner = address(this);
    }

    function testInitialDeploymentAndInitialization() public view {
        assertEq(counter.counter(), 0);
        assertEq(counter.owner(), owner);
    }

    function testImplementationCannotBeInitializedDirectly() public {
        CounterV1 implementation = new CounterV1();
        vm.expectRevert();
        implementation.initialize();
    }

    function testIncrementAndDecrement() public {
        counter.increment();
        counter.increment();
        assertEq(counter.counter(), 2);
        counter.decrement();
        assertEq(counter.counter(), 1);
    }

    function testDecrementAtZeroReverts() public {
        vm.expectRevert();
        counter.decrement();
    }

    function testOnlyOwnerCanUpgrade() public {
        CounterV2 next = new CounterV2();
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(OwnableUpgradeable.OwnableUnauthorizedAccount.selector, alice)
        );
        counter.upgradeToAndCall(address(next), bytes(""));
    }

    function testUpgradePreservesStorageAndAddsV2Functionality() public {
        counter.increment();
        counter.increment();
        CounterV2 next = new CounterV2();
        counter.upgradeToAndCall(address(next), bytes(""));

        CounterV2 upgraded = CounterV2(address(counter));
        assertEq(upgraded.counter(), 2);
        assertEq(upgraded.owner(), owner);
        upgraded.resetCounter();
        assertEq(upgraded.counter(), 0);
    }

    function testResetCounterIsOwnerOnly() public {
        CounterV2 next = new CounterV2();
        counter.upgradeToAndCall(address(next), bytes(""));
        counter.increment();
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(OwnableUpgradeable.OwnableUnauthorizedAccount.selector, alice)
        );
        CounterV2(address(counter)).resetCounter();
    }
}
