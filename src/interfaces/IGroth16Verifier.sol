// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Unified Groth16 Verifier Interface
/// @notice Provides a unified interface for all Groth16 verifier implementations.
/// @dev The proof format is unified as uint256[8]:
///      - proof[0], proof[1]: G1 point A (x, y)
///      - proof[2..5]: G2 point B (x0, x1, y0, y1)
///      - proof[6], proof[7]: G1 point C (x, y)
///      The adapter layer handles translation to each specific verifier's expected format.
interface IGroth16Verifier {
    /// @notice Verify a Groth16 proof
    /// @param proof The unified proof format (8 elements)
    /// @param inputs The public inputs (dynamic length array)
    /// @return True if the proof is valid, false otherwise
    function verifyProof(
        uint256[8] calldata proof,
        uint256[] calldata inputs
    ) external view returns (bool);
}
