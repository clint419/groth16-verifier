// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./GnarkGroth16Verifier.sol"; // Groth16 verification contract
import "./MerkleProof.sol"; // Merkle proof verification library

/**
 * @dev Main verification contract, integrating Groth16 verification and Merkle proof verification
 * According to the task requirements:
 * 1. Verify Groth16 proof
 * 2. Verify Merkle proof
 * 3. Verify that the root matches the proof.publicInputs
 */
contract MainVerifier {
    // Groth16 verification contract instance
    GnarkGroth16Verifier public immutable groth16Verifier;
    
    /**
     * @dev Constructor
     */
    constructor() {
        groth16Verifier = new GnarkGroth16Verifier();
    }
        
    /**
     * @dev Verification function
     * @param groth16Proof Groth16 proof (8 uint256 values)
     * @param merkleProof Merkle proof
     * @param leaf Leaf node value
     * @param publicInputs Public inputs (37 circuit inputs + 1 Merkle root)
     * @return Whether the verification is successful
     */
    function verifyProof(
        uint256[8] calldata groth16Proof,
        bytes32[] calldata merkleProof,
        bytes32 leaf,
        uint256[38] calldata publicInputs
    ) external view returns (bool) {
        // Verify Groth16 proof with first 37 inputs
        (bool groth16Valid, ) = address(groth16Verifier).staticcall(abi.encodeWithSelector(
            GnarkGroth16Verifier.verifyProof.selector,
            groth16Proof,
            getCircuitInputs(publicInputs)
        ));
        if (!groth16Valid) {
            return false;
        }
        
        // Extract and verify Merkle root
        bytes32 expectedRoot = bytes32(publicInputs[37]);
        bool merkleValid = MerkleProof.verifyCalldata(merkleProof, expectedRoot, leaf);
        if (!merkleValid) {
            return false;
        }
        
        return true;
    }
    
    /**
     * @dev Extract first 37 elements from calldata as circuit inputs
     * @dev The calldata layout for uint256[38] starts at offset 0x64 (after selector + data offset)
     * @return circuitInputs First 37 elements for Groth16 verification
     */
    function getCircuitInputs(uint256[38] calldata inputs) private pure returns (uint256[37] memory circuitInputs) {
        uint256 ptr;
        assembly {
            ptr := inputs
        }
        assembly {
            calldatacopy(circuitInputs, add(ptr, 0x20), 0x4A0)
        }
    }
}