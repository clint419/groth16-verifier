// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MainVerifier.sol";
import "../src/gnark/Groth16Verifier.sol";
import "../src/Hashes.sol";

contract MainVerifierTest is Test {
    MainVerifier public verifier;
    Groth16Verifier public groth16Verifier;

    event GasSnapshot(string name, uint256 gas);

    function setUp() public {
        verifier = new MainVerifier();
        groth16Verifier = new Groth16Verifier();
    }

    function testConstructor() public view {
        assert(address(verifier) != address(0));
        assert(address(verifier.groth16Verifier()) != address(0));
    }

    function testVerifyProof_EmptyMerkleProof() public {
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(0);
        uint256[38] memory publicInputs;
        
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = i + 1;
        }
        publicInputs[37] = 0;

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false, "Should fail with invalid proof");
    }

    function testVerifyProof_DifferentPublicInputs() public {
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(uint256(100));
        uint256[38] memory publicInputs;
        
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = uint256(keccak256(abi.encodePacked(i)));
        }
        publicInputs[37] = uint256(keccak256(abi.encodePacked("root")));

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false, "Should fail with invalid proof");
    }

    function testVerifyProof_MerkleProofDepth1() public {
        bytes32 left = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 root = bytes32(uint256(123));
        
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        
        bytes32[] memory merkleProof = new bytes32[](1);
        merkleProof[0] = right;
        
        bytes32 leaf = left;
        
        uint256[38] memory publicInputs;
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = i + 1;
        }
        publicInputs[37] = uint256(root);

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false, "Should fail with invalid proof");
    }

    function testVerifyProof_InvalidMerkleRoot() public {
        bytes32 correctRoot = bytes32(uint256(100));
        bytes32 wrongRoot = bytes32(uint256(200));
        
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(0);
        
        uint256[38] memory publicInputs;
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = i + 1;
        }
        publicInputs[37] = uint256(wrongRoot);

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false, "Should fail with wrong merkle root");
    }

    function testVerifyProof_Gas_Basic() public {
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(0);
        uint256[38] memory publicInputs;
        
        for (uint256 i = 0; i < 38; i++) {
            publicInputs[i] = i;
        }

        uint256 gas = gasleft();
        verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        gas = gas - gasleft();
        
        emit log_named_uint("Gas MainVerifier.verifyProof (basic):", gas);
    }

    function testVerifyProof_Gas_Depth1Merkle() public {
        bytes32 left = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 root = Hashes.poseidonBN254(left, right);
        
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        
        bytes32[] memory merkleProof = new bytes32[](1);
        merkleProof[0] = right;
        
        bytes32 leaf = left;
        
        uint256[38] memory publicInputs;
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = i + 1;
        }
        publicInputs[37] = uint256(root);

        uint256 gas = gasleft();
        verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        gas = gas - gasleft();
        
        emit log_named_uint("Gas MainVerifier.verifyProof (depth 1 merkle):", gas);
    }

    function testVerifyProof_Gas_Depth2Merkle() public {
        bytes32 leaf0 = bytes32(uint256(1));
        bytes32 leaf1 = bytes32(uint256(2));
        bytes32 leaf2 = bytes32(uint256(3));
        bytes32 leaf3 = bytes32(uint256(4));
        
        bytes32 hash0 = Hashes.poseidonBN254(leaf0, leaf1);
        bytes32 hash1 = Hashes.poseidonBN254(leaf2, leaf3);
        bytes32 root = Hashes.poseidonBN254(hash0, hash1);
        
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        
        bytes32[] memory merkleProof = new bytes32[](2);
        merkleProof[0] = leaf1;
        merkleProof[1] = hash1;
        
        bytes32 leaf = leaf0;
        
        uint256[38] memory publicInputs;
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = i + 1;
        }
        publicInputs[37] = uint256(root);

        uint256 gas = gasleft();
        verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        gas = gas - gasleft();
        
        emit log_named_uint("Gas MainVerifier.verifyProof (depth 2 merkle):", gas);
    }

    function testVerifyProof_Gas_Depth3Merkle() public {
        bytes32[8] memory leaves;
        for (uint256 i = 0; i < 8; i++) {
            leaves[i] = bytes32(i + 1);
        }
        
        bytes32[4] memory level1;
        for (uint256 i = 0; i < 4; i++) {
            level1[i] = Hashes.poseidonBN254(leaves[2*i], leaves[2*i+1]);
        }
        
        bytes32[2] memory level2;
        level2[0] = Hashes.poseidonBN254(level1[0], level1[1]);
        level2[1] = Hashes.poseidonBN254(level1[2], level1[3]);
        
        bytes32 root = Hashes.poseidonBN254(level2[0], level2[1]);
        
        uint256[8] memory groth16Proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        
        bytes32[] memory merkleProof = new bytes32[](3);
        merkleProof[0] = leaves[1];
        merkleProof[1] = level1[1];
        merkleProof[2] = level2[1];
        
        uint256[38] memory publicInputs;
        for (uint256 i = 0; i < 37; i++) {
            publicInputs[i] = i + 1;
        }
        publicInputs[37] = uint256(root);

        uint256 gas = gasleft();
        verifier.verifyProof(groth16Proof, merkleProof, leaves[0], publicInputs);
        gas = gas - gasleft();
        
        emit log_named_uint("Gas MainVerifier.verifyProof (depth 3 merkle):", gas);
    }

    function testGroth16Verifier_Gas_verifyProof() public {
        uint256[8] memory proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        uint256[37] memory input;
        
        for (uint256 i = 0; i < 37; i++) {
            input[i] = i + 1;
        }

        uint256 gas = gasleft();
        try groth16Verifier.verifyProof(proof, input) {
            gas = gas - gasleft();
        } catch {
            gas = gas - gasleft();
            emit log_named_uint("Gas Groth16 verifyProof (failed):", gas);
            return;
        }
        
        emit log_named_uint("Gas Groth16 verifyProof:", gas);
    }

    function testGroth16Verifier_Gas_verifyCompressedProof() public {
        uint256[4] memory compressedProof = [uint256(0), 0, 0, 0];
        uint256[37] memory input;
        
        for (uint256 i = 0; i < 37; i++) {
            input[i] = i + 1;
        }

        uint256 gas = gasleft();
        try groth16Verifier.verifyCompressedProof(compressedProof, input) {
            gas = gas - gasleft();
        } catch {
            gas = gas - gasleft();
            emit log_named_uint("Gas Groth16 verifyCompressedProof (failed):", gas);
            return;
        }
        
        emit log_named_uint("Gas Groth16 verifyCompressedProof:", gas);
    }

    function testGroth16Verifier_Gas_compressProof() public {
        uint256[8] memory proof;
        for (uint256 i = 0; i < 8; i++) {
            proof[i] = i;
        }

        uint256 gas = gasleft();
        try groth16Verifier.compressProof(proof) {
            gas = gas - gasleft();
        } catch {
            gas = gas - gasleft();
            emit log_named_uint("Gas Groth16 compressProof (failed):", gas);
            return;
        }
        
        emit log_named_uint("Gas Groth16 compressProof:", gas);
    }

    function testGasComparison_DifferentPublicInputsCount() public {
        uint256[8] memory proof = [uint256(0), 0, 0, 0, 0, 0, 0, 0];
        
        for (uint256 count = 1; count <= 37; count++) {
            uint256[37] memory input;
            for (uint256 i = 0; i < count; i++) {
                input[i] = i + 1;
            }
            
            uint256 gas = gasleft();
            try groth16Verifier.verifyProof(proof, input) {
                gas = gas - gasleft();
            } catch {
                gas = gas - gasleft();
            }
            
            emit log_named_uint("Gas with public inputs:", gas);
        }
    }
}
