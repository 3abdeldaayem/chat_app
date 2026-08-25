import 'package:chat_app/chats/views/chats_view.dart';
import 'package:chat_app/profile/views/profile_view.dart';
import 'package:chat_app/search/views/search_view.dart';
import 'package:chat_app/utils/debouncer.dart';
import 'package:flutter/material.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
static const routeName = 'HomeView';
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with SingleTickerProviderStateMixin {
  int currentBottomIndex = 0;
  int currentTabIndex = 0; 
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  

  final Debouncer debouncer = Debouncer(milliseconds: 350);
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        setState(() {
          currentTabIndex = tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SearchBar(
                        onChanged: (value) {
                          debouncer.run((){
                          setState(() {
                            searchQuery = value;
                          });
                        });
                        },
                        controller: searchController,
                        hintText: ('Search Chat'),
                        leading: Icon(Icons.search),),
                    ),
                    SizedBox(width: 15,),
                       Container(width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Color.fromARGB(255, 240, 235, 235),),
                        
                        child: Image.asset('assets/images/Scan.png',height: 40,))
                  ],
                ),
                SizedBox(height: 35,),
                TabBar(
                  labelStyle: TextStyle(fontSize: 20),
                  tabAlignment: .center,
                  dragStartBehavior: .start,
                  unselectedLabelColor: Colors.black,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.purple,
                  indicatorColor: Colors.purple,
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Chats',),
                    Tab(text: 'Friends'),
                    Tab(text: 'Profile'),]),
                    const SizedBox(height: 20),
            
                Expanded(
                  child: TabBarView(
                    children: [ChatsView(searchQuery: searchQuery), const SearchView(), const ProfileView()],
                  ),
                ),
                
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.symmetric(vertical: 2),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                      spreadRadius: 0,
                      offset: Offset(0,-6),
                      blurRadius: 10,
                      color: Colors.black12)],
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(20),topRight: Radius.circular(20))
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(20),topRight: Radius.circular(20)),
                    child: BottomNavigationBar(
                      iconSize: 50,
                      elevation: 8,
                      type: BottomNavigationBarType.fixed,
                      showSelectedLabels: false,
                      showUnselectedLabels: false,
                      selectedItemColor: Colors.purple,
                      currentIndex:currentBottomIndex ,
                      onTap: (index) {
                        setState(() {
                          currentBottomIndex = index;
                        }); 
                      },
                      items: [
                        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: ''),
                        BottomNavigationBarItem(icon: Icon(Icons.person_add_alt_outlined), label: ''),
                        BottomNavigationBarItem(icon: Icon(Icons.settings), label: ''),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }
}