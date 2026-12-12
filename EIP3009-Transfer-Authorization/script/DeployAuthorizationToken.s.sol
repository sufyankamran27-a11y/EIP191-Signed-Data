// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Script} from "forge-std/Script.sol";
import {AuthorizationToken} from "../src/AuthorizationToken.sol";

contract DeployAuthorizationToken is Script {
    function run() external returns (AuthorizationToken token) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address initialHolder = vm.addr(deployerPrivateKey);
        uint256 initialSupply = 1_000_000 ether;

        vm.startBroadcast(deployerPrivateKey);
        token = new AuthorizationToken(initialHolder, initialSupply);
        vm.stopBroadcast();
    }
}
