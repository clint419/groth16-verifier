// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IGroth16Verifier} from "../interfaces/IGroth16Verifier.sol";
import {Groth16Verifier as Risc0Verifier} from "../risc0/Groth16Verifier.sol";

/// @title Risc0 Groth16 Verifier Adapter
/// @notice Adapts the unified IGroth16Verifier interface to Risc0's specific signature
/// @dev Risc0 uses a different proof format:
///      - Unified: uint256[8] = [A_x, A_y, B_x0, B_x1, B_y0, B_y1, C_x, C_y]
///      - Risc0:   _pA[2], _pB[2][2], _pC[2]
///      This adapter performs the proof format translation.
contract Risc0VerifierAdapter is IGroth16Verifier {
    uint256 private constant INPUT_COUNT = 5;

    Risc0Verifier public immutable verifier;

    constructor(address _verifier) {
        verifier = Risc0Verifier(_verifier);
    }

    /// @notice Verify a Groth16 proof using the Risc0 verifier
    /// @dev Converts unified proof format to Risc0's decomposed G1/G2 point format
    /// @param proof Unified proof format (8 elements)
    ///      - proof[0], proof[1]: G1 point A (x, y)
    ///      - proof[2], proof[3], proof[4], proof[5]: G2 point B (x0, x1, y0, y1)
    ///      - proof[6], proof[7]: G1 point C (x, y)
    /// @param inputs Dynamic public inputs array (uses first 5 elements)
    /// @return True if proof is valid, false otherwise
    function verifyProof(
        uint256[8] calldata proof,
        uint256[] calldata inputs
    ) external view returns (bool) {
        if (inputs.length < INPUT_COUNT) {
            return false;
        }

        uint256[5] memory pubSignals;
        for (uint256 i = 0; i < INPUT_COUNT; i++) {
            pubSignals[i] = inputs[i];
        }

        uint256[2] memory pA = [proof[0], proof[1]];

        uint256[2][2] memory pB;
        pB[0][0] = proof[2];
        pB[0][1] = proof[3];
        pB[1][0] = proof[4];
        pB[1][1] = proof[5];

        uint256[2] memory pC = [proof[6], proof[7]];

        (bool success, ) = address(verifier).staticcall(
            abi.encodeWithSelector(
                Risc0Verifier.verifyProof.selector,
                pA,
                pB,
                pC,
                pubSignals
            )
        );

        return success;
    }
}
