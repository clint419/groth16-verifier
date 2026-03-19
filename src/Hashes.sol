// SPDX-License-Identifier: MIT
// OpenZeppelin Contracts (last updated v5.3.0) (utils/cryptography/Hashes.sol)

pragma solidity ^0.8.20;

import "../lib/poseidon-solidity/contracts/PoseidonT3.sol";

/**
 * @dev Library of standard hash functions.
 *
 * _Available since v5.1._
 */
library Hashes {
    /**
     * @dev Commutative Poseidon BN254 hash of a sorted pair of bytes32. Frequently used when working with merkle proofs.
     *
     * NOTE: Equivalent to the `standardNodeHash` in our https://github.com/OpenZeppelin/merkle-tree[JavaScript library].
     */
    function poseidonBN254(bytes32 a, bytes32 b) internal pure returns (bytes32) {
        if (a < b) {
            uint[2] memory input = [uint256(a), uint256(b)];
            return bytes32(PoseidonT3.hash(input));
        } else {
            uint[2] memory input = [uint256(b), uint256(a)];
            return bytes32(PoseidonT3.hash(input));
        }
    }
}

