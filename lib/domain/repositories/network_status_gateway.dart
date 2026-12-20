abstract interface class NetworkStatusGateway {
  Future<bool> get isAvailable;
  Stream<bool> get changes;
}
