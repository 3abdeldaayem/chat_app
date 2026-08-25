import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_database/ui/utils/stream_subscriber_mixin.dart';


part 'presence_state.dart';

class PresenceCubit extends Cubit<PresenceState> {
  final List<StreamSubscription> subscriptions = [];
  final Map<String,dynamic> currentPresenceMap = {};
  PresenceCubit() : super(PresenceInitial());

void monitorUsers(List<String> userIds){
  clearSubscriptions();

  final database = FirebaseDatabase.instance;
  for(String userId in userIds){
    final userRef = database.ref('presence/$userId');
    final sub = userRef.onValue.listen((DatabaseEvent dbEvent) {
      final data = dbEvent.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        currentPresenceMap[userId] = {
          'status': data['status'] ?? 'offline',
          'last_seen': data['last_seen'] ?? 0,
        };
      } else {
        currentPresenceMap[userId] = {'status': 'offline', 'last_seen': 0};
      }
      emit(PresenceLoaded(usersPresence: Map.from(currentPresenceMap)));
    });
    subscriptions.add(sub);
  }
}
void clearSubscriptions(){
  for(var sub in subscriptions){
    sub.cancel();
  }
  subscriptions.clear();
}

@override
Future<void> close(){
  clearSubscriptions();
  return super.close();
}
}
