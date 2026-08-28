// lib/routes/app_route.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ParentSync/features/auth/screens/auth_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_page.dart';
import '../../features/rooms/screens/create_room_screen.dart';
import '../../features/rooms/screens/join_room_screen.dart';
import '../../features/rooms/screens/room_selection_screen.dart';
import '../../features/tasks/screens/routine_list_screen.dart';
import '../../features/tasks/screens/add_task_screen.dart';
import '../../features/tasks/screens/task_swipe_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/main_navigation_screen.dart';
import '../../features/profile/screens/family_members_screen.dart';
import '../../features/profile/screens/family_member_detail_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/tasks/screens/activity_detail_screen.dart';
import '../../features/profile/screens/notification_screen.dart';
import '../../features/tasks/screens/manage_tasks_screen.dart';
import '../../features/tasks/screens/add_assigned_task_screen.dart';
import '../../features/tasks/screens/urgent_call_screen.dart'; 

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/splash',
      refreshListenable: authProvider,

      redirect: (context, state) {
        final isLoggedIn = authProvider.currentUser != null;
        final path = state.uri.toString();
        if (path == '/splash') {
          return null;
        }

        if (!isLoggedIn && path != '/login' && path != '/onboarding') {
          return '/onboarding';
        }

        return null;
      },

      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const MainNavigationScreen(),
        ),
        GoRoute(
          path: '/room-selection',
          builder: (context, state) => const RoomSelectionScreen(),
        ),
        GoRoute(
          path: '/create-room',
          builder: (context, state) => const CreateRoomScreen(),
        ),
        GoRoute(
          path: '/join-room',
          builder: (context, state) => const JoinRoomScreen(),
        ),
        GoRoute(
          path: '/routine-list',
          builder: (context, state) => const RoutineListScreen(),
        ),
        GoRoute(
          path: '/add-task',
          builder: (context, state) => const AddTaskScreen(),
        ),
        GoRoute(
          path: '/task-swipe',
          builder: (context, state) => const TaskSwipeScreen(),
        ),
        GoRoute(
          path: '/edit-profile',
          builder: (context, state) => const EditProfileScreen(),
        ),
        GoRoute(
          path: '/family-members',
          builder: (context, state) => const FamilyMembersScreen(),
        ),
        GoRoute(
          path: '/family-member-detail',
          builder: (context, state) {
            final memberData = state.extra as Map<String, dynamic>;
            return FamilyMemberDetailScreen(memberData: memberData);
          },
        ),
        GoRoute(
          path: '/activity-detail',
          builder: (context, state) {
            final args = state.extra as Map<String, dynamic>;
            return ActivityDetailScreen(
              task: args['task'],
              assigneeName: args['assigneeName'],
            );
          },
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationScreen(),
        ),
        GoRoute(
          path: '/manage-tasks',
          builder: (context, state) => const ManageTasksScreen(),
        ),
        GoRoute(
          path: '/add-assigned-task',
          builder: (context, state) => const AddAssignedTaskScreen(),
        ),
        GoRoute(
          path: '/urgent-call',
          builder: (context, state) {
            final taskTitle = state.extra as String? ?? 'Tugas Penting';
            return UrgentCallScreen(taskTitle: taskTitle, taskId: 'urgent');
          },
        ),
      ],
    );
  }
}
