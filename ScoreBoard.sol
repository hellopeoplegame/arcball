// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Arc Ball ScoreBoard
/// @notice Minimal on-chain leaderboard for the Arc Ball game, built for Arc Testnet.
///         Anyone can submit a score with a tiny USDC fee (Arc's native gas token).
///         This contract is OPTIONAL: the game's frontend works without it by doing
///         a plain self-transfer with the score embedded in calldata. Deploy this
///         if you want a real, queryable, on-chain leaderboard instead.
contract ScoreBoard {
    struct Entry {
        address player;
        uint256 score;
        uint256 timestamp;
    }

    Entry[] public entries;
    mapping(address => uint256) public bestScoreOf;

    event ScoreSubmitted(address indexed player, uint256 score, uint256 timestamp);

    /// @notice Submit a score. Accepts any msg.value as a symbolic fee (can be 0).
    function submitScore(uint256 score) external payable {
        entries.push(Entry({ player: msg.sender, score: score, timestamp: block.timestamp }));
        if (score > bestScoreOf[msg.sender]) {
            bestScoreOf[msg.sender] = score;
        }
        emit ScoreSubmitted(msg.sender, score, block.timestamp);
    }

    function totalEntries() external view returns (uint256) {
        return entries.length;
    }

    /// @notice Returns the last `count` submitted entries (newest first).
    function recentEntries(uint256 count) external view returns (Entry[] memory) {
        uint256 len = entries.length;
        uint256 n = count > len ? len : count;
        Entry[] memory out = new Entry[](n);
        for (uint256 i = 0; i < n; i++) {
            out[i] = entries[len - 1 - i];
        }
        return out;
    }
}
