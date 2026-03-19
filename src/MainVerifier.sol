// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IGroth16Verifier.sol";
import "./MerkleProof.sol";

/// @title Main Verifier
/// @notice Unified verifier that supports multiple Groth16 implementations via adapters
/// @dev Uses the adapter pattern to support different verifier implementations:
///      - GnarkVerifierAdapter (37 public inputs)
///      - SP1VerifierAdapter (5 public inputs)
///      - Risc0VerifierAdapter (5 public inputs)
contract MainVerifier {
    uint256 private constant CIRCUIT_INPUT_COUNT = 37;
    uint256 private constant MERKLE_ROOT_INDEX = 37;
    uint256 private constant BN254_SCALAR_FIELD = 0x30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

    IGroth16Verifier public immutable groth16Verifier;

    /// @notice Constructor
    /// @param _groth16Verifier Address of the adapter contract implementing IGroth16Verifier
    constructor(address _groth16Verifier) {
        groth16Verifier = IGroth16Verifier(_groth16Verifier);
    }

    /// @notice Verify a Groth16 proof
    /// @param groth16Proof The proof in unified format (uint256[8])
    /// @param merkleProof Merkle proof for the leaf
    /// @param leaf The leaf hash
    /// @param publicInputs All public inputs (38 elements, index 37 is merkle root)
    /// @return True if the proof is valid, false otherwise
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

        uint256[] memory inputsArray = new uint256[](CIRCUIT_INPUT_COUNT);
        for (uint256 i = 0; i < CIRCUIT_INPUT_COUNT; i++) {
            inputsArray[i] = circuitInputs[i];
        }

        return groth16Verifier.verifyProof(groth16Proof, inputsArray);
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
