// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IGroth16Verifier} from "../interfaces/IGroth16Verifier.sol";
import {Groth16Verifier as GnarkVerifier} from "../gnark/Groth16Verifier.sol";

/// @title Gnark Groth16 Verifier Adapter
/// @notice Adapts the unified IGroth16Verifier interface to Gnark's specific signature
/// @dev This adapter wraps an already-deployed GnarkVerifier and translates calls
contract GnarkVerifierAdapter is IGroth16Verifier {
    uint256 private constant INPUT_COUNT = 37;

    GnarkVerifier public immutable verifier;

    constructor(address _verifier) {
        verifier = GnarkVerifier(_verifier);
    }

    /// @notice Verify a Groth16 proof using the Gnark verifier
    /// @dev Converts dynamic inputs[] to fixed-size uint256[37] and delegates to GnarkVerifier
    /// @param proof Unified proof format (8 elements)
    /// @param inputs Dynamic public inputs array
    /// @return True if proof is valid, false otherwise
    function verifyProof(
        uint256[8] calldata proof,
        uint256[] calldata inputs
    ) external view returns (bool) {
        if (inputs.length < INPUT_COUNT) {
            return false;
        }

        uint256[INPUT_COUNT] memory circuitInputs;
        for (uint256 i = 0; i < INPUT_COUNT; i++) {
            circuitInputs[i] = inputs[i];
        }

        (bool success, ) = address(verifier).staticcall(
            abi.encodeWithSelector(GnarkVerifier.verifyProof.selector, proof, circuitInputs)
        );

        return success;
    }
}
