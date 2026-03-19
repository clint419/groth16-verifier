// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MainVerifier.sol";
import "../src/Hashes.sol";
import "../src/gnark/Groth16Verifier.sol";
import "../src/adapters/GnarkVerifierAdapter.sol";

contract MainVerifierForkTest is Test {
    MainVerifier public verifier;
    GnarkVerifierAdapter public adapter;

    function setUp() public {
        string memory rpcUrl = vm.envOr("MAINNET_RPC_URL", string("https://ethereum.publicnode.com"));
        vm.createSelectFork(rpcUrl);

        GnarkVerifier gnarkVerifier = new GnarkVerifier();
        adapter = new GnarkVerifierAdapter(address(gnarkVerifier));
        verifier = new MainVerifier(address(adapter));
    }

    // ─── Merkle Proof Tests ───────────────────────────────────────

    function testFork_MerkleProofDepth1_ValidRoot() public {
        bytes32 left = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 root = Hashes.poseidonBN254(left, right);

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](1);
        merkleProof[0] = right;
        bytes32 leaf = left;

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[37] = uint256(root);

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false);
    }

    function testFork_MerkleProofDepth2_ValidRoot() public {
        bytes32 leaf0 = bytes32(uint256(1));
        bytes32 leaf1 = bytes32(uint256(2));
        bytes32 leaf2 = bytes32(uint256(3));
        bytes32 leaf3 = bytes32(uint256(4));

        bytes32 hash0 = Hashes.poseidonBN254(leaf0, leaf1);
        bytes32 hash1 = Hashes.poseidonBN254(leaf2, leaf3);
        bytes32 root = Hashes.poseidonBN254(hash0, hash1);

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](2);
        merkleProof[0] = leaf1;
        merkleProof[1] = hash1;

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[37] = uint256(root);

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf0, publicInputs);
        assertEq(result, false);
    }

    function testFork_MerkleProofDepth3_ValidRoot() public {
        bytes32[8] memory leaves;
        for (uint i = 0; i < 8; i++) leaves[i] = bytes32(i + 1);

        bytes32[4] memory level1;
        for (uint i = 0; i < 4; i++) level1[i] = Hashes.poseidonBN254(leaves[2*i], leaves[2*i+1]);

        bytes32[2] memory level2;
        level2[0] = Hashes.poseidonBN254(level1[0], level1[1]);
        level2[1] = Hashes.poseidonBN254(level1[2], level1[3]);

        bytes32 root = Hashes.poseidonBN254(level2[0], level2[1]);

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](3);
        merkleProof[0] = leaves[1];
        merkleProof[1] = level1[1];
        merkleProof[2] = level2[1];

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[37] = uint256(root);

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaves[0], publicInputs);
        assertEq(result, false);
    }

    // ─── Public Input Validation Tests ────────────────────────────

    function testFork_PublicInputOutOfField_ReturnsFalse() public {
        uint256 BN254_SCALAR_FIELD = 0x30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(0);

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[0] = BN254_SCALAR_FIELD;

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false);
    }

    function testFork_AllPublicInputsOutOfField_ReturnsFalse() public {
        uint256 BN254_SCALAR_FIELD = 0x30644e72e131a029b85045b68181585d2833e84879b9709143e1f593f0000001;

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(0);

        uint256[38] memory publicInputs;
        for (uint i = 0; i < 38; i++) {
            publicInputs[i] = BN254_SCALAR_FIELD + i;
        }

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false);
    }

    // ─── Merkle Root Mismatch Tests ──────────────────────────────

    function testFork_MerkleRootMismatch_ReturnsFalse() public {
        bytes32 correctRoot = bytes32(uint256(100));
        bytes32 wrongRoot = bytes32(uint256(200));

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](0);
        bytes32 leaf = bytes32(0);

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[37] = uint256(wrongRoot);

        bool result = verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        assertEq(result, false);
    }

    // ─── Gas Snapshot on Fork ─────────────────────────────────────

    function testFork_GasSnapshot_Depth1Merkle() public {
        bytes32 left = bytes32(uint256(1));
        bytes32 right = bytes32(uint256(2));
        bytes32 root = Hashes.poseidonBN254(left, right);

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](1);
        merkleProof[0] = right;
        bytes32 leaf = left;

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[37] = uint256(root);

        uint256 gas = gasleft();
        verifier.verifyProof(groth16Proof, merkleProof, leaf, publicInputs);
        gas = gas - gasleft();

        emit log_named_uint("Gas on mainnet fork (depth-1 merkle):", gas);
    }

    function testFork_GasSnapshot_Depth3Merkle() public {
        bytes32[8] memory leaves;
        for (uint i = 0; i < 8; i++) leaves[i] = bytes32(i + 1);

        bytes32[4] memory level1;
        for (uint i = 0; i < 4; i++) level1[i] = Hashes.poseidonBN254(leaves[2*i], leaves[2*i+1]);

        bytes32[2] memory level2;
        level2[0] = Hashes.poseidonBN254(level1[0], level1[1]);
        level2[1] = Hashes.poseidonBN254(level1[2], level1[3]);

        bytes32 root = Hashes.poseidonBN254(level2[0], level2[1]);

        uint256[8] memory groth16Proof = [uint256(0),0,0,0,0,0,0,0];
        bytes32[] memory merkleProof = new bytes32[](3);
        merkleProof[0] = leaves[1];
        merkleProof[1] = level1[1];
        merkleProof[2] = level2[1];

        uint256[38] memory publicInputs = _defaultPublicInputs();
        publicInputs[37] = uint256(root);

        uint256 gas = gasleft();
        verifier.verifyProof(groth16Proof, merkleProof, leaves[0], publicInputs);
        gas = gas - gasleft();

        emit log_named_uint("Gas on mainnet fork (depth-3 merkle):", gas);
    }

    // ─── Groth16 Verifier Immutable Address ──────────────────────

    function testFork_Groth16VerifierDeployed() public view {
        assert(address(verifier.groth16Verifier()) != address(0));
    }

    // ─── Helper ───────────────────────────────────────────────────

    function _defaultPublicInputs() internal pure returns (uint256[38] memory p) {
        for (uint i = 0; i < 37; i++) {
            p[i] = i + 1;
        }
    }
}
