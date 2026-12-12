// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Script} from "forge-std/Script.sol";
import {SufyanNFT} from "../src/SufyanNFT.sol";

/// @notice Deploys SufyanNFT, mints IDs 1 and 2, and transfers ID 1.
contract DeploySufyanNFT is Script {
    function run() external returns (SufyanNFT nft) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address recipient = vm.envAddress("RECIPIENT_ADDRESS");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);
        nft = new SufyanNFT();
        nft.mint(deployer, 1);
        nft.mint(deployer, 2);
        nft.transferFrom(deployer, recipient, 1);
        vm.stopBroadcast();
    }
}
