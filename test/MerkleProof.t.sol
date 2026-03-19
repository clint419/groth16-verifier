// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MerkleProof.sol";
import "../src/Hashes.sol";

contract MerkleProofTest is Test {
    function testVerifyEmptyProof() public pure {
        bytes32 leaf = bytes32(uint256(1));
        bytes32 root = leaf;
        
        bytes32[] memory proof = new bytes32[](0);
        
        bool result = MerkleProof.verify(proof, root, leaf);
        assertTrue(result, "Empty proof should verify if leaf equals root");
    }

    function testVerifySingleProof() public pure {
        bytes32 left = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 root = Hashes.poseidonBN254(left, right);
        
        bytes32[] memory proof = new bytes32[](1);
        proof[0] = right;
        
        bool result = MerkleProof.verify(proof, root, left);
        assertTrue(result, "Single proof should verify correctly");
    }

    function testVerifyTwoLevelProof() public pure {
        bytes32 leaf0 = bytes32(uint256(1));
        bytes32 leaf1 = bytes32(uint256(2));
        bytes32 leaf2 = bytes32(uint256(3));
        bytes32 leaf3 = bytes32(uint256(4));
        
        bytes32 hash0 = Hashes.poseidonBN254(leaf0, leaf1);
        bytes32 hash1 = Hashes.poseidonBN254(leaf2, leaf3);
        bytes32 root = Hashes.poseidonBN254(hash0, hash1);
        
        bytes32[] memory proof = new bytes32[](2);
        proof[0] = leaf1;
        proof[1] = hash1;
        
        bool result = MerkleProof.verify(proof, root, leaf0);
        assertTrue(result, "Two level proof should verify correctly");
    }

    function testVerifyInvalidProof() public pure {
        bytes32 leaf = bytes32(uint256(1));
        bytes32 wrongLeaf = bytes32(uint256(2));
        bytes32 root = Hashes.poseidonBN254(leaf, leaf);
        
        bytes32[] memory proof = new bytes32[](1);
        proof[0] = leaf;
        
        bool result = MerkleProof.verify(proof, root, wrongLeaf);
        assertFalse(result, "Invalid proof should not verify");
    }

    function testProcessProof() public pure {
        bytes32 leaf = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 expectedRoot = Hashes.poseidonBN254(leaf, right);
        
        bytes32[] memory proof = new bytes32[](1);
        proof[0] = right;
        
        bytes32 computedRoot = MerkleProof.processProof(proof, leaf);
        assertEq(computedRoot, expectedRoot, "Processed proof should match expected root");
    }

    function testVerifyWithWrongRoot() public pure {
        bytes32 leaf = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 correctRoot = Hashes.poseidonBN254(leaf, right);
        bytes32 wrongRoot = bytes32(uint256(999));
        
        bytes32[] memory proof = new bytes32[](1);
        proof[0] = right;
        
        bool result = MerkleProof.verify(proof, wrongRoot, leaf);
        assertFalse(result, "Proof should not verify with wrong root");
    }

    function testMerkleTree_Depth3() public pure {
        bytes32[8] memory leaves = [
            bytes32(uint256(1)),
            bytes32(uint256(2)),
            bytes32(uint256(3)),
            bytes32(uint256(4)),
            bytes32(uint256(5)),
            bytes32(uint256(6)),
            bytes32(uint256(7)),
            bytes32(uint256(8))
        ];
        
        bytes32[4] memory level1;
        for (uint256 i = 0; i < 4; i++) {
            level1[i] = Hashes.poseidonBN254(leaves[2*i], leaves[2*i+1]);
        }
        
        bytes32[2] memory level2;
        level2[0] = Hashes.poseidonBN254(level1[0], level1[1]);
        level2[1] = Hashes.poseidonBN254(level1[2], level1[3]);
        
        bytes32 root = Hashes.poseidonBN254(level2[0], level2[1]);
        
        bytes32[] memory proof = new bytes32[](3);
        proof[0] = leaves[1];
        proof[1] = level1[1];
        proof[2] = level2[1];
        
        bool result = MerkleProof.verify(proof, root, leaves[0]);
        assertTrue(result, "Depth 3 Merkle tree should verify");
    }

    function testMerkleTree_Depth4() public pure {
        bytes32[16] memory leaves;
        for (uint256 i = 0; i < 16; i++) {
            leaves[i] = bytes32(i + 1);
        }
        
        bytes32[8] memory level1;
        for (uint256 i = 0; i < 8; i++) {
            level1[i] = Hashes.poseidonBN254(leaves[2*i], leaves[2*i+1]);
        }
        
        bytes32[4] memory level2;
        for (uint256 i = 0; i < 4; i++) {
            level2[i] = Hashes.poseidonBN254(level1[2*i], level1[2*i+1]);
        }
        
        bytes32[2] memory level3;
        level3[0] = Hashes.poseidonBN254(level2[0], level2[1]);
        level3[1] = Hashes.poseidonBN254(level2[2], level2[3]);
        
        bytes32 root = Hashes.poseidonBN254(level3[0], level3[1]);
        
        bytes32[] memory proof = new bytes32[](4);
        proof[0] = leaves[1];
        proof[1] = level1[1];
        proof[2] = level2[1];
        proof[3] = level3[1];
        
        bool result = MerkleProof.verify(proof, root, leaves[0]);
        assertTrue(result, "Depth 4 Merkle tree should verify");
    }

    function testMerkleTree_AllLeaves() public pure {
        bytes32 leaf0 = bytes32(uint256(1));
        bytes32 leaf1 = bytes32(uint256(2));
        
        bytes32 hash0 = Hashes.poseidonBN254(leaf0, leaf1);
        bytes32 root = hash0;
        
        bytes32[] memory proof = new bytes32[](1);
        proof[0] = leaf1;
        
        bool result = MerkleProof.verify(proof, root, leaf0);
        assertTrue(result, "All leaves test");
    }
}
