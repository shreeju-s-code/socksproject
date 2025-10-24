import 'package:shared_preferences/shared_preferences.dart';

class IpRepository {
  IpRepository._private();
  static final IpRepository _instance = IpRepository._private();
  factory IpRepository() => _instance;

  String _ip = '192.168.1.8'; // default
  String get ip => _ip;

  /* call this once at app start */
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _ip = prefs.getString('server_ip') ?? _ip;
  }

  /* call this from the settings screen */
  Future<void> save(String newIp) async {
    _ip = newIp.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', _ip);
  }
}
