import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:bloc_test/bloc_test.dart';

/// A mocked [NotificationsListCubit], for the page and route tests: they
/// script its state with `whenListen` and verify what the page asks of it.
class MockNotificationsListCubit extends MockCubit<NotificationsListState>
    implements NotificationsListCubit {}
