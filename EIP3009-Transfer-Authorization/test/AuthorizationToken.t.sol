// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {AuthorizationToken} from "../src/AuthorizationToken.sol";

contract AuthorizationTokenTest is Test {
    uint256 private constant HOLDER_PRIVATE_KEY = 0xA11CE;
    uint256 private constant RELAYER_PRIVATE_KEY = 0xB0B;
    uint256 private constant RECIPIENT_PRIVATE_KEY = 0xCAFE;
    uint256 private constant INITIAL_SUPPLY = 1_000_000 ether;
    uint256 private constant TRANSFER_VALUE = 100 ether;

    AuthorizationToken private token;
    address private holder;
    address private recipient;
    address private relayer;

    bytes32 private constant TRANSFER_TYPEHASH = keccak256(
        "TransferWithAuthorization(address from,address to,uint256 value,uint256 validAfter,uint256 validBefore,bytes32 nonce)"
    );
    bytes32 private constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );

    function setUp() public {
        holder = vm.addr(HOLDER_PRIVATE_KEY);
        recipient = vm.addr(RECIPIENT_PRIVATE_KEY);
        relayer = vm.addr(RELAYER_PRIVATE_KEY);
        token = new AuthorizationToken(holder, INITIAL_SUPPLY);
        vm.warp(1_700_000_000);
    }

    function testValidAuthorizationSucceeds() public {
        bytes32 nonce = keccak256("valid");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_699_999_999, 1_700_000_100);

        vm.prank(relayer);
        token.transferWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );

        assertEq(token.balanceOf(recipient), TRANSFER_VALUE);
        assertEq(token.balanceOf(holder), INITIAL_SUPPLY - TRANSFER_VALUE);
        assertTrue(token.authorizationState(holder, nonce));
    }

    function testInvalidSignatureFails() public {
        bytes32 nonce = keccak256("invalid");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_699_999_999, 1_700_000_100);

        // A signature for one recipient cannot be changed to pay another.
        vm.expectRevert(AuthorizationToken.InvalidSignature.selector);
        token.transferWithAuthorization(
            holder, address(0x1234), TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );
    }

    function testExpiredAuthorizationFails() public {
        bytes32 nonce = keccak256("expired");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_699_999_999, 1_699_999_999);

        vm.expectRevert(AuthorizationToken.AuthorizationExpired.selector);
        token.transferWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_699_999_999, nonce, signature
        );
    }

    function testNotYetValidAuthorizationFails() public {
        bytes32 nonce = keccak256("future");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_700_000_000, 1_700_000_100);

        vm.expectRevert(AuthorizationToken.AuthorizationNotYetValid.selector);
        token.transferWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_700_000_000, 1_700_000_100, nonce, signature
        );
    }

    function testReusedNonceFails() public {
        bytes32 nonce = keccak256("one-time");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_699_999_999, 1_700_000_100);

        token.transferWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );

        vm.expectRevert(AuthorizationToken.AuthorizationAlreadyUsed.selector);
        token.transferWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );
    }

    function testRelayerCanSubmitAuthorization() public {
        bytes32 nonce = keccak256("relayed");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_699_999_999, 1_700_000_100);

        vm.prank(relayer);
        token.transferWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );

        assertEq(token.balanceOf(recipient), TRANSFER_VALUE);
        assertTrue(token.authorizationState(holder, nonce));
    }

    function testReceiveWithAuthorizationRequiresRecipientAndTransfers() public {
        bytes32 nonce = keccak256("receive");
        bytes memory signature = _sign(holder, recipient, TRANSFER_VALUE, nonce, 1_699_999_999, 1_700_000_100);

        vm.prank(relayer);
        vm.expectRevert(AuthorizationToken.CallerMustBePayee.selector);
        token.receiveWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );

        vm.prank(recipient);
        token.receiveWithAuthorization(
            holder, recipient, TRANSFER_VALUE, 1_699_999_999, 1_700_000_100, nonce, signature
        );
        assertEq(token.balanceOf(recipient), TRANSFER_VALUE);
    }

    function _sign(
        address signer,
        address to,
        uint256 value,
        bytes32 nonce,
        uint256 validAfter,
        uint256 validBefore
    ) private view returns (bytes memory) {
        bytes32 structHash = keccak256(
            abi.encode(TRANSFER_TYPEHASH, signer, to, value, validAfter, validBefore, nonce)
        );
        bytes32 domainSeparator = keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                keccak256(bytes("Authorization Token")),
                keccak256(bytes("1")),
                block.chainid,
                address(token)
            )
        );
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", domainSeparator, structHash));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(HOLDER_PRIVATE_KEY, digest);
        return abi.encodePacked(r, s, v);
    }
}
