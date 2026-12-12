// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {EIP191Verifier} from "../src/EIP191Verifier.sol";

interface Vm {
    function addr(uint256 privateKey) external returns (address);
    function sign(uint256 privateKey, bytes32 digest) external returns (uint8 v, bytes32 r, bytes32 s);
}

contract EIP191VerifierTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    uint256 private constant SIGNER_PRIVATE_KEY = 0xA11CE;
    EIP191Verifier private verifier;

    function setUp() public {
        verifier = new EIP191Verifier();
    }

    function testOriginalMessageSignatureSucceeds() public {
        string memory message = "Hello, EIP-191!";
        require(verifier.verify(message, _sign(message), vm.addr(SIGNER_PRIVATE_KEY)), "valid signature should pass");
    }

    function testChangingOneWordMakesVerificationFail() public {
        string memory signedMessage = "Approve transfer";
        require(
            !verifier.verify("Reject transfer", _sign(signedMessage), vm.addr(SIGNER_PRIVATE_KEY)),
            "changed message should fail"
        );
    }

    function testIncorrectSignerAddressFails() public {
        string memory message = "Hello, EIP-191!";
        require(!verifier.verify(message, _sign(message), address(0xBEEF)), "wrong signer should fail");
    }

    function testInvalidSignatureFails() public {
        require(
            !verifier.verify("Hello, EIP-191!", new bytes(65), vm.addr(SIGNER_PRIVATE_KEY)),
            "invalid signature should fail"
        );
    }

    function testWrongSignatureLengthFails() public view {
        require(!verifier.verify("message", hex"1234", address(0xBEEF)), "wrong length should fail");
    }

    function _sign(string memory message) private returns (bytes memory) {
        bytes memory prefix = abi.encodePacked("\x19Ethereum Signed Message:\n", _decimal(bytes(message).length));
        bytes32 digest = keccak256(bytes.concat(prefix, bytes(message)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(SIGNER_PRIVATE_KEY, digest);
        return abi.encodePacked(r, s, v);
    }

    function _decimal(uint256 value) private pure returns (string memory) {
        if (value == 0) return "0";
        uint256 digits = 0;
        uint256 remaining = value;
        while (remaining != 0) { digits++; remaining /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits--;
            buffer[digits] = bytes1(uint8(48 + value % 10));
            value /= 10;
        }
        return string(buffer);
    }
}
