// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract InteractionLogger {
    struct Interaction {
        address user;
        uint256 timestamp;
        uint256 id;
    }

    Interaction[] private interactions;
    event InteractionLogged(address indexed user, uint256 timestamp, uint256 id);

    /// @notice Call this to record an interaction. No inputs required.
    function interact() external {
        uint256 id = interactions.length; // id starts at 0
        interactions.push(Interaction({
            user: msg.sender,
            timestamp: block.timestamp,
            id: id
        }));
        emit InteractionLogged(msg.sender, block.timestamp, id);
    }

    /// @notice Returns total number of recorded interactions. No inputs required.
    function totalInteractions() public view returns (uint256) {
        return interactions.length;
    }

    /// @notice Returns the most recent interaction. No inputs required.
    /// If no interactions exist, returns zero-address and zeroes.
    function getLastInteraction() public view returns (address user, uint256 timestamp, uint256 id) {
        if (interactions.length == 0) {
            return (address(0), 0, 0);
        }
        Interaction storage it = interactions[interactions.length - 1];
        return (it.user, it.timestamp, it.id);
    }

    /// @notice Returns the caller's interactions (ids and timestamps). No inputs required.
    /// This function filters stored interactions for msg.sender and returns parallel arrays.
    function getMyInteractions() public view returns (uint256[] memory ids, uint256[] memory timestamps) {
        uint256 count = 0;
        // first pass: count how many belong to msg.sender
        for (uint256 i = 0; i < interactions.length; i++) {
            if (interactions[i].user == msg.sender) {
                count++;
            }
        }

        ids = new uint256[](count);
        timestamps = new uint256[](count);
        uint256 j = 0;
        // second pass: fill arrays
        for (uint256 i = 0; i < interactions.length; i++) {
            if (interactions[i].user == msg.sender) {
                ids[j] = interactions[i].id;
                timestamps[j] = interactions[i].timestamp;
                j++;
            }
        }
        return (ids, timestamps);
    }

    /// @notice Return all interactions as three parallel arrays: users, timestamps, ids. No inputs required.
    /// NOTE: returning the entire history can be expensive in gas for very large arrays if used in a transaction;
    /// but as a view call from off-chain it's fine.
    function getAllInteractions() public view returns (address[] memory users, uint256[] memory timestamps, uint256[] memory ids) {
        uint256 n = interactions.length;
        users = new address[](n);
        timestamps = new uint256[](n);
        ids = new uint256[](n);

        for (uint256 i = 0; i < n; i++) {
            Interaction storage it = interactions[i];
            users[i] = it.user;
            timestamps[i] = it.timestamp;
            ids[i] = it.id;
        }
        return (users, timestamps, ids);
    }
}
