// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IRegistry.sol";

/// @title ContainerRegistry
/// @notice Basic traceability for containers (batch or single).
contract ContainerRegistry {
    IRegistry public registry;
    address public owner;
    uint256 public nextContainerId;

    enum Role { None, Exporter, FreightForwarder, NVOCC, VOCC, Admin }

    struct Container {
        uint256 id;
        string containerType;
        string currentDepot;
        string currentPort;
        address ownerAddr;
        bool inTransit;
        bool active;
    }

    mapping(uint256 => Container) public containers;
    mapping(string => uint256) public containerRefToId; // optional external reference mapping

    event ContainerRegistered(uint256 indexed id, string containerType, string currentDepot);
    event ContainerMoved(uint256 indexed id, string from, string to, uint256 timestamp);

    modifier onlyAdminOrNVOCCOrFF() {
        uint8 r = registry.getRole(msg.sender);
        require(r == uint8(Role.NVOCC) || r == uint8(Role.FreightForwarder) || r == uint8(Role.Admin), "Not authorized");
        _;
    }

    constructor(address _registry) {
        registry = IRegistry(_registry);
        owner = msg.sender;
        nextContainerId = 1;
    }

    function registerContainer(string calldata _containerType, string calldata _depot, string calldata _port, address _ownerAddr, string calldata _externalRef) external onlyAdminOrNVOCCOrFF returns (uint256) {
        uint256 id = nextContainerId++;
        containers[id] = Container(id, _containerType, _depot, _port, _ownerAddr, false, true);
        if (bytes(_externalRef).length > 0) {
            containerRefToId[_externalRef] = id;
        }
        emit ContainerRegistered(id, _containerType, _depot);
        return id;
    }

    function moveContainer(uint256 _id, string calldata _from, string calldata _to) external onlyAdminOrNVOCCOrFF {
        Container storage c = containers[_id];
        require(c.id != 0, "Unknown container");
        c.currentDepot = _to; // simplify: store last known depot/port in currentDepot
        emit ContainerMoved(_id, _from, _to, block.timestamp);
    }

    function getContainerIdByRef(string calldata _externalRef) external view returns (uint256) {
        return containerRefToId[_externalRef];
    }
}
