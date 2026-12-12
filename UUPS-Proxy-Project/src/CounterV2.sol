// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CounterV1} from "./CounterV1.sol";

/// @notice V2 appends behavior without changing V1's storage layout.
contract CounterV2 is CounterV1 {
    function resetCounter() external onlyOwner {
        counter = 0;
    }
}
