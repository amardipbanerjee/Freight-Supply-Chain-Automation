// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Registry {
    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct Participant {
        address wallet;
        string orgId;
        Role role;
        bool active;
    }

    mapping(address => Participant) public participants;
    address public owner;

    event ParticipantRegistered(address wallet, string orgId, Role role);
    event ParticipantRevoked(address wallet);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function register(address _wallet, string calldata _orgId, Role _role) external onlyOwner {
        participants[_wallet] = Participant(_wallet, _orgId, _role, true);
        emit ParticipantRegistered(_wallet, _orgId, _role);
    }

    function revoke(address _wallet) external onlyOwner {
        participants[_wallet].active = false;
        emit ParticipantRevoked(_wallet);
    }

    function getRole(address _wallet) external view returns (uint8) {
        return uint8(participants[_wallet].role);
    }
}
