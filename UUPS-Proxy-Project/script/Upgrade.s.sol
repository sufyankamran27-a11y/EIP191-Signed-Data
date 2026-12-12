// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {CounterV2} from "../src/CounterV2.sol";

contract Upgrade is Script {
    function run() external returns (CounterV2 implementation) {
        address proxy = vm.envAddress("PROXY_ADDRESS");
        uint256 ownerKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(ownerKey);

        implementation = new CounterV2();
        CounterV2(proxy).upgradeToAndCall(address(implementation), bytes(""));

        vm.stopBroadcast();
    }
}
