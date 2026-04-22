// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {IERC20, SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract MerkleAirdrop {
    using SafeERC20 for IERC20;

    address[] claimers;
    bytes32 private immutable i__merkleRoot;
    IERC20 private immutable i__airdropToken;
    mapping[address claimer => bool] private s__claimed;

    constructor(bytes32 merkleRoot, IERC20  airdropToken) {
        i__merkleRoot = merkleRoot;
        i__airdropToken = airdropToken;
       
    }

    function claim(address account, uint256 amount, bytes32[] calldata merkleProof) external {
        if (s__claimed[account]) {
            revert MerkleAirdrop__AlreadyClaimed();
        }
        // calculate using the account and the amount, the hash -> leaf mode
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
        if (!MerkleProof.verify(merkleProof, i__merkleRoot, leaf)) {
            revert MerkleAirdrop__InvalidProof();
        }
        emit Claimed(account, amount);
        i__airdropToken.safeTransfer(account, amount);
       
    }
}

