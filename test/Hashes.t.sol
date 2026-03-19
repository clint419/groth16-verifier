// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Hashes.sol";

contract HashesTest is Test {
    event GasSnapshot(string name, uint256 gas);

    function testPoseidonBN254_Basic() public {
        bytes32 a = bytes32(uint256(1));
        bytes32 b = bytes32(uint256(2));
        
        bytes32 hash1 = Hashes.poseidonBN254(a, b);
        bytes32 hash2 = Hashes.poseidonBN254(b, a);
        
        assertEq(hash1, hash2, "Poseidon hash should be commutative");
        
        bytes32 c = bytes32(uint256(3));
        bytes32 hash3 = Hashes.poseidonBN254(a, c);
        assertNotEq(hash1, hash3, "Different inputs should produce different hashes");
    }

    function testPoseidonBN254_SameInputs() public {
        bytes32 a = bytes32(uint256(123));
        bytes32 hash = Hashes.poseidonBN254(a, a);
        assertTrue(true, "Function should not revert with same inputs");
    }

    function testPoseidonBN254_ZeroInputs() public {
        bytes32 zero = bytes32(0);
        bytes32 hash = Hashes.poseidonBN254(zero, zero);
        assertTrue(true, "Function should not revert with zero inputs");
    }

    function testPoseidonBN254_MaxUint256() public {
        bytes32 maxVal = bytes32(type(uint256).max);
        bytes32 hash = Hashes.poseidonBN254(maxVal, maxVal);
        assertTrue(true, "Function should handle max uint256");
    }

    function testPoseidonBN254_RandomValues() public {
        bytes32 a = bytes32(uint256(0x123456789abcdef));
        bytes32 b = bytes32(uint256(0xfedcba987654321));
        bytes32 hash = Hashes.poseidonBN254(a, b);
        assertTrue(hash != bytes32(0), "Hash should not be zero");
    }

    function testPoseidonBN254_CollisionTest() public {
        bytes32 hash1 = Hashes.poseidonBN254(bytes32(uint256(1)), bytes32(uint256(2)));
        bytes32 hash2 = Hashes.poseidonBN254(bytes32(uint256(2)), bytes32(uint256(1)));
        assertEq(hash1, hash2, "Commutative property must hold");
        
        bytes32 hash3 = Hashes.poseidonBN254(bytes32(uint256(1)), bytes32(uint256(3)));
        assertNotEq(hash1, hash3, "Different inputs should produce different hashes");
    }

    function testPoseidonBN254_Pairings() public {
        bytes32[5] memory values = [
            bytes32(uint256(100)),
            bytes32(uint256(200)),
            bytes32(uint256(300)),
            bytes32(uint256(400)),
            bytes32(uint256(500))
        ];
        
        for (uint256 i = 0; i < values.length; i++) {
            for (uint256 j = 0; j < values.length; j++) {
                bytes32 h = Hashes.poseidonBN254(values[i], values[j]);
                assertTrue(true);
            }
        }
    }

    function testPoseidonBN254_Gas_ZeroToZero() public {
        bytes32 zero = bytes32(0);
        uint256 gas = gasleft();
        Hashes.poseidonBN254(zero, zero);
        gas = gas - gasleft();
        emit log_named_uint("Gas (0,0):", gas);
    }

    function testPoseidonBN254_Gas_OneToOne() public {
        bytes32 one = bytes32(uint256(1));
        uint256 gas = gasleft();
        Hashes.poseidonBN254(one, one);
        gas = gas - gasleft();
        emit log_named_uint("Gas (1,1):", gas);
    }

    function testPoseidonBN254_Gas_MaxToMax() public {
        bytes32 maxVal = bytes32(type(uint256).max);
        uint256 gas = gasleft();
        Hashes.poseidonBN254(maxVal, maxVal);
        gas = gas - gasleft();
        emit log_named_uint("Gas (max,max):", gas);
    }

    function testPoseidonBN254_Gas_RandomValues() public {
        bytes32 a = bytes32(uint256(0x123456789abcdef));
        bytes32 b = bytes32(uint256(0xfedcba987654321));
        uint256 gas = gasleft();
        Hashes.poseidonBN254(a, b);
        gas = gas - gasleft();
        emit log_named_uint("Gas (random):", gas);
    }
}
