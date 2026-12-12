// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {CounterV1} from "../src/CounterV1.sol";

contract Deploy is Script {
    function run() external returns (CounterV1 implementation, ERC1967Proxy proxy) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerKey);

        implementation = new CounterV1();
        proxy = new ERC1967Proxy(
            address(implementation), abi.encodeCall(CounterV1.initialize, ())
        );

        vm.stopBroadcast();
    }
}
