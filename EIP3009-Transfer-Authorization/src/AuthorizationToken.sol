// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {EIP712} from "openzeppelin-contracts/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "openzeppelin-contracts/contracts/utils/cryptography/ECDSA.sol";

/// @notice An ERC-20 token that supports gasless EIP-3009 transfers.
/// @dev A token holder signs an authorization off-chain. Anyone can submit it
///      through transferWithAuthorization; receiveWithAuthorization restricts
///      submission to the intended recipient.
contract AuthorizationToken is ERC20, EIP712 {
    bytes32 private constant TRANSFER_WITH_AUTHORIZATION_TYPEHASH = keccak256(
        "TransferWithAuthorization(address from,address to,uint256 value,uint256 validAfter,uint256 validBefore,bytes32 nonce)"
    );

    /// @notice True after an authorization nonce has been used by its signer.
    mapping(address account => mapping(bytes32 nonce => bool used)) public authorizationState;

    error AuthorizationNotYetValid();
    error AuthorizationExpired();
    error AuthorizationAlreadyUsed();
    error InvalidSignature();
    error CallerMustBePayee();

    event AuthorizationUsed(address indexed authorizer, bytes32 indexed nonce);

    /// @param initialHolder Account that receives the initial token supply.
    /// @param initialSupply Amount of tokens to mint, in the smallest unit.
    constructor(address initialHolder, uint256 initialSupply)
        ERC20("Authorization Token", "AUTH")
        EIP712("Authorization Token", "1")
    {
        _mint(initialHolder, initialSupply);
    }

    /// @notice Submit a signed transfer. Any account may relay and pay gas.
    function transferWithAuthorization(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce,
        bytes calldata signature
    ) external {
        _useAuthorization(from, to, value, validAfter, validBefore, nonce, signature);
        _transfer(from, to, value);
    }

    /// @notice Submit a signed transfer as its intended recipient.
    /// @dev This form is useful when the recipient needs to ensure the transfer
    ///      cannot be submitted by a different relayer.
    function receiveWithAuthorization(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce,
        bytes calldata signature
    ) external {
        if (msg.sender != to) revert CallerMustBePayee();
        _useAuthorization(from, to, value, validAfter, validBefore, nonce, signature);
        _transfer(from, to, value);
    }

    function _useAuthorization(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce,
        bytes calldata signature
    ) private {
        // validAfter is exclusive and validBefore is inclusive, as in EIP-3009.
        if (block.timestamp <= validAfter) revert AuthorizationNotYetValid();
        if (block.timestamp > validBefore) revert AuthorizationExpired();
        if (authorizationState[from][nonce]) revert AuthorizationAlreadyUsed();

        // EIP-712 binds the signature to this token contract and chain.
        bytes32 structHash = keccak256(
            abi.encode(
                TRANSFER_WITH_AUTHORIZATION_TYPEHASH,
                from,
                to,
                value,
                validAfter,
                validBefore,
                nonce
            )
        );
        bytes32 digest = _hashTypedDataV4(structHash);
        address signer = ECDSA.recover(digest, signature);
        if (signer != from) revert InvalidSignature();

        // Mark the nonce before moving tokens. If the transfer reverts, this
        // state change also reverts, so a valid authorization can be retried.
        authorizationState[from][nonce] = true;
        emit AuthorizationUsed(from, nonce);
    }
}
