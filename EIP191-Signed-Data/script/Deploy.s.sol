// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {EIP191Verifier} from "../src/EIP191Verifier.sol";

interface Vm {
    function envUint(string calldata name) external returns (uint256);
    function startBroadcast(uint256 privateKey) external;
    function stopBroadcast() external;
}

/// @notice Deploys EIP191Verifier to the chain selected by the RPC URL.
contract Deploy {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function run() external returns (EIP191Verifier verifier) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        verifier = new EIP191Verifier();
        vm.stopBroadcast();
    }
}
