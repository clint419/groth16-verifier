// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IGroth16Verifier} from "../interfaces/IGroth16Verifier.sol";
import {Verifier as SP1Verifier} from "../sp1/Groth16Verifier.sol";

/// @title SP1 Groth16 Verifier Adapter
/// @notice Adapts the unified IGroth16Verifier interface to SP1's specific signature
/// @dev SP1 uses uint256[5] for public inputs (only 5 inputs vs gnark's 37)
contract SP1VerifierAdapter is IGroth16Verifier {
    uint256 private constant INPUT_COUNT = 5;

    SP1Verifier public immutable verifier;

    constructor(address _verifier) {
        verifier = SP1Verifier(_verifier);
    }

    /// @notice Verify a Groth16 proof using the SP1 verifier
    /// @dev Converts dynamic inputs[] to fixed-size uint256[5] and delegates to SP1Verifier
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
            abi.encodeWithSelector(SP1Verifier.verifyProof.selector, proof, circuitInputs)
        );

        return success;
    }
}
