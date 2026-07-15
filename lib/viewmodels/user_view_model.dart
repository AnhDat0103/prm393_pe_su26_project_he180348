import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';
import '../repositories/user_repository.dart';
import '../repositories/sqlite_user_repository.dart';

part 'user_view_model.g.dart';

class UserState {
  final List<UserModel> items;
  final bool isLoading;

  const UserState({
    this.items = const <UserModel>[],
    this.isLoading = false,
  });

  UserState copyWith({
    List<UserModel>? items,
    bool? isLoading,
  }) {
    // TODO: Trả về UserState mới, field nào null thì giữ giá trị hiện tại.
    return UserState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@riverpod
UserRepository userRepository(UserRepositoryRef ref) {
  return SqliteUserRepository();
}

@riverpod
class UserViewModel extends _$UserViewModel {
  @override
  UserState build() {
    // TODO: Gọi repository.getUsers(), cập nhật state.items và isLoading=false.
    Future.microtask(() => loadUsers());
    return const UserState(isLoading: true);
  }

  Future<void> loadUsers() async {
    final repository = ref.read(userRepositoryProvider);
    final users = await repository.getUsers();
    state = UserState(items: users, isLoading: false);
  }

  Future<void> addUser({
    required String fullName,
    required String email,
    required String avatar,
  }) async {
    // TODO:
    // 1. Tính id mới = danh sách rỗng ? 1 : max(id hiện có) + 1.
    // 2. Tạo UserModel mới.
    // 3. Gọi repository.addUser.
    // 4. Cập nhật state để UI render lại.
    final repository = ref.read(userRepositoryProvider);
    final user = UserModel(
      id: 0,
      fullName: fullName,
      email: email,
      avatar: avatar,
    );
    await repository.addUser(user);
    await loadUsers();
  }

  Future<void> updateUser(UserModel user) async {
    // TODO: Gọi repository.updateUser và cập nhật đúng phần tử theo id trong state.
    final repository = ref.read(userRepositoryProvider);
    await repository.updateUser(user);
    await loadUsers();
  }

  Future<void> deleteUser(int id) async {
    // TODO: Gọi repository.deleteUser và xoá đúng phần tử theo id trong state.
    final repository = ref.read(userRepositoryProvider);
    await repository.deleteUser(id);
    await loadUsers();
  }
}
