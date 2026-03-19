// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./gnark/Groth16Verifier.sol";
import "./MerkleProof.sol";

contract MainVerifier {
    uint256 private constant CIRCUIT_INPUT_COUNT = 37;
    uint256 private constant MERKLE_ROOT_INDEX = 37;
    uint256 private constant BN254_SCALAR_FIELD = 0x30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    Groth16Verifier public immutable groth16Verifier;

    constructor() {
        groth16Verifier = new Groth16Verifier();
    }

    function verifyProof(
        uint256[8] calldata groth16Proof,
        bytes32[] calldata merkleProof,
        bytes32 leaf,
        uint256[38] calldata publicInputs
    ) external view returns (bool) {
        if (!_arePublicInputsValid(publicInputs)) {
            return false;
        }

        bytes32 merkleRootFromInput = bytes32(publicInputs[MERKLE_ROOT_INDEX]);

        if (!MerkleProof.verifyCalldata(merkleProof, merkleRootFromInput, leaf)) {
            return false;
        }

        uint256[37] memory circuitInputs = _slicePublicInputs(publicInputs);

        (bool success, ) = address(groth16Verifier).staticcall(
            abi.encodeWithSelector(Groth16Verifier.verifyProof.selector, groth16Proof, circuitInputs)
        );

        return success;
    }

    function _arePublicInputsValid(uint256[38] calldata publicInputs) private view returns (bool) {
        for (uint256 i = 0; i < 38; i++) {
            if (publicInputs[i] >= BN254_SCALAR_FIELD) {
                return false;
            }
        }
        return true;
    }

    function _slicePublicInputs(uint256[38] calldata inputs) private pure returns (uint256[37] memory circuitInputs) {
        for (uint256 i = 0; i < CIRCUIT_INPUT_COUNT; i++) {
            circuitInputs[i] = inputs[i];
        }
    }
}