// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {SufyanNFT} from "../src/SufyanNFT.sol";

contract SufyanNFTTest is Test {
    SufyanNFT private nft;
    address private deployer = makeAddr("deployer");
    address private recipient = makeAddr("recipient");

    function setUp() public {
        vm.prank(deployer);
        nft = new SufyanNFT();
    }

    function testCollectionNameAndSymbol() public view {
        assertEq(nft.name(), "SufyanNFT");
        assertEq(nft.symbol(), "SNFT");
    }

    function testMintTwoDistinctTokenIds() public {
        vm.startPrank(deployer);
        nft.mint(deployer, 1);
        nft.mint(deployer, 2);
        vm.stopPrank();

        assertEq(nft.ownerOf(1), deployer);
        assertEq(nft.ownerOf(2), deployer);
        assertEq(nft.balanceOf(deployer), 2);
    }

    function testCannotMintAnAlreadyUsedTokenId() public {
        vm.prank(deployer);
        nft.mint(deployer, 1);

        vm.prank(deployer);
        vm.expectRevert();
        nft.mint(recipient, 1);
    }

    function testTransferTokenOneAndVerifyBothOwners() public {
        vm.startPrank(deployer);
        nft.mint(deployer, 1);
        nft.mint(deployer, 2);
        nft.transferFrom(deployer, recipient, 1);
        vm.stopPrank();

        assertEq(nft.ownerOf(1), recipient);
        assertEq(nft.ownerOf(2), deployer);
        assertEq(nft.balanceOf(recipient), 1);
        assertEq(nft.balanceOf(deployer), 1);
    }
}
