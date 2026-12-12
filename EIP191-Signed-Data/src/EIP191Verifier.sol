// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title EIP191Verifier
/// @notice Verifies signatures created with the `personal_sign` message format.
contract EIP191Verifier {
    // secp256k1n / 2; rejecting larger s values prevents signature malleability.
    uint256 private constant SECP256K1_HALF_ORDER =
        0x7fffffffffffffffffffffffffffffff5d576e7357a4501ddfe92f46681b20a0;

    /// @notice Checks whether `signature` was made by `expectedSigner` for `message`.
    /// @dev EIP-191 prefix is "\x19Ethereum Signed Message:\n" + message byte length.
    function verify(
        string calldata message,
        bytes calldata signature,
        address expectedSigner
    ) external pure returns (bool) {
        if (signature.length != 65 || expectedSigner == address(0)) return false;

        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := calldataload(signature.offset)
            s := calldataload(add(signature.offset, 32))
            v := byte(0, calldataload(add(signature.offset, 64)))
        }

        if (v < 27) v += 27;
        if ((v != 27 && v != 28) || uint256(s) > SECP256K1_HALF_ORDER) return false;

        bytes memory prefix = abi.encodePacked(
            "\x19Ethereum Signed Message:\n",
            _toDecimal(bytes(message).length)
        );
        bytes32 digest = keccak256(bytes.concat(prefix, bytes(message)));
        address recoveredSigner = ecrecover(digest, v, r, s);

        return recoveredSigner != address(0) && recoveredSigner == expectedSigner;
    }

    /// @dev Converts an unsigned integer to decimal ASCII bytes.
    function _toDecimal(uint256 value) private pure returns (string memory) {
        if (value == 0) return "0";

        uint256 digits = 0;
        uint256 remaining = value;
        while (remaining != 0) {
            digits++;
            remaining /= 10;
        }

        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits--;
            // The remainder is always 0..9, so this conversion fits in uint8.
            // forge-lint: disable-next-line(unsafe-typecast)
            buffer[digits] = bytes1(uint8(48 + value % 10));
            value /= 10;
        }
        return string(buffer);
    }
}
