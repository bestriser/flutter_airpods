enum ConnectionStatus {
  connected,
  disconnected;

  static ConnectionStatus fromName(String name) {
    switch (name) {
      case "connected":
        return ConnectionStatus.connected;
      case "disconnected":
      default:
        return ConnectionStatus.disconnected;
    }
  }
}
