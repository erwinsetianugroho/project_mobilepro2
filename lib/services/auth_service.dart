import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/profile_model.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;
  bool get isAuthenticated => currentUser != null;

  // Sign Up with user metadata that triggers public.profiles insertion
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String? nim,
    required String kategori, // 'mahasiswa_ubsi' or 'umum'
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone': phone,
        'nim': nim,
        'kategori': kategori,
        'role': 'user', // Default role
      },
    );
    return response;
  }

  // Sign In
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign Out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Fetch current user's profile
  Future<ProfileModel?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        return ProfileModel.fromJson(data);
      }

      // Auto-heal: Jika data profil di database belum terbuat, buat sekarang dari metadata user
      final meta = user.userMetadata ?? {};
      final newProfile = {
        'id': user.id,
        'full_name':
            meta['full_name'] ??
            (user.email != null ? user.email!.split('@').first : 'Pengguna'),
        'phone': meta['phone'],
        'nim': meta['nim'],
        'kategori': meta['kategori'] ?? 'umum',
        'role': meta['role'] ?? 'user',
      };

      final inserted = await _supabase
          .from('profiles')
          .upsert(newProfile)
          .select()
          .single();
      return ProfileModel.fromJson(inserted);
    } catch (e) {
      // Fallback in-memory agar pengguna yang login tidak pernah terjebak/terlempar keluar
      final meta = user.userMetadata ?? {};
      return ProfileModel(
        id: user.id,
        fullName:
            meta['full_name'] ??
            (user.email != null ? user.email!.split('@').first : 'Pengguna'),
        phone: meta['phone'],
        nim: meta['nim'],
        kategori: meta['kategori'] ?? 'umum',
        role: meta['role'] ?? 'user',
      );
    }
  }
}
