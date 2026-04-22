// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {IERC20, SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract MerkleAirdrop {
    using SafeERC20 for IERC20;

    error MerkleAirdrop__AlreadyClaimed();
    error MerkleAirdrop__InvalidProof();
    error MerkleAirdrop__InvalidSignature();

    event Claimed(address indexed account, uint256 amount);

    address[] claimers;
    bytes32 private immutable i__merkleRoot;
    IERC20 private immutable i__airdropToken;
    mapping(address claimer => bool) private s__claimed;

    constructor(bytes32 merkleRoot, IERC20  airdropToken) {
        i__merkleRoot = merkleRoot;
        i__airdropToken = airdropToken;
       
    }

    function claim(address account, uint256 amount, bytes32[] calldata merkleProof, uint8 v, bytes32 r, bytes32 s) external {
        if (!_isValidSignature(account, getMessageHash(account, amount), v, r, s)) {
            revert MerkleAirdrop__InvalidSignature();
        }
        _claim(account, amount, merkleProof);
    }

    function claim(address account, uint256 amount, bytes32[] calldata merkleProof) external {
        _claim(account, amount, merkleProof);
    }

    function getMessageHash(address account, uint256 amount) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(account, amount));
    }

    function _claim(address account, uint256 amount, bytes32[] calldata merkleProof) private {
        if (s__claimed[account]) {
            revert MerkleAirdrop__AlreadyClaimed();
        }
        // calculate using the account and the amount, the hash -> leaf mode
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
        if (!MerkleProof.verify(merkleProof, i__merkleRoot, leaf)) {
            revert MerkleAirdrop__InvalidProof();
        }
        s__claimed[account] = true;
        emit Claimed(account, amount);
        i__airdropToken.safeTransfer(account, amount);
       
    }

    function _isValidSignature(address account, bytes32 digest, uint8 v, bytes32 r, bytes32 s)
        private
        pure
        returns (bool)
    {
        return ECDSA.recover(digest, v, r, s) == account;
    }
}
