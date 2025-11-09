// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title PortRegistry
/// @notice Register ports (id, name, slot capacity). Only Admin/VOCC can register/update.
contract PortRegistry {
    IRegistry public registry;
    address public owner;
    uint256 public nextId;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct Port {
        uint256 id;
        string name;
        string country;
        uint256 slotCapacityTEU;
        bool active;
    }

    mapping(uint256 => Port) public ports;
    mapping(string => uint256) public portNameToId;

    event PortRegistered(uint256 indexed id, string name, uint256 slotCapacityTEU);
    event PortUpdated(uint256 indexed id, uint256 slotCapacityTEU, bool active);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyAdminOrVOCC() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.VOCC) || r == uint8(Role.Admin), "Not VOCC/Admin");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
        nextId = 1;
    }

    /// @notice Register a new port
    function registerPort(string calldata _name, string calldata _country, uint256 _slotCapacity) external onlyAdminOrVOCC returns (uint256) {
        require(portNameToId[_name] == 0, "Port exists");
        uint256 id = nextId++;
        ports[id] = Port(id, _name, _country, _slotCapacity, true);
        portNameToId[_name] = id;
        emit PortRegistered(id, _name, _slotCapacity);
        return id;
    }

    /// @notice Update slot capacity or active status
    function updatePort(uint256 _id, uint256 _slotCapacity, bool _active) external onlyAdminOrVOCC {
        Port storage p = ports[_id];
        require(p.id != 0, "Unknown port");
        p.slotCapacityTEU = _slotCapacity;
        p.active = _active;
        emit PortUpdated(_id, _slotCapacity, _active);
    }

    function getPortIdByName(string calldata _name) external view returns (uint256) {
        return portNameToId[_name];
    }
}
