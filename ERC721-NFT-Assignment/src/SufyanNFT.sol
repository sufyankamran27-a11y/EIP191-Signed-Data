// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// @title SufyanNFT
/// @notice A simple ERC-721 collection for the Foundry assignment.
contract SufyanNFT is ERC721 {
    constructor() ERC721("SufyanNFT", "SNFT") {}

    /// @notice Mint a token to `recipient`.
    /// @dev ERC-721 reverts if `tokenId` has already been minted.
    function mint(address recipient, uint256 tokenId) external {
        _safeMint(recipient, tokenId);
    }
}
