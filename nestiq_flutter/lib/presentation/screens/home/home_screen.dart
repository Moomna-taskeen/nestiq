import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Good Morning 👋', style: TextStyle(fontSize: 13, color: Colors.grey)),
            Text('Find Your Home', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
          ],
        ),
        actions: [
          CircleAvatar(backgroundColor: Color(0xFF185FA5), child: Icon(Icons.person, color: Colors.white, size: 20)),
          SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(child: TextField(decoration: InputDecoration(hintText: 'Search properties...', border: InputBorder.none))),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['All', 'Buy', 'Rent', 'Commercial', 'Land'].map((cat) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: cat == 'All' ? const Color(0xFF185FA5) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(cat, style: TextStyle(color: cat == 'All' ? Colors.white : Colors.black, fontWeight: FontWeight.w500)),
                )).toList(),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Featured Listings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, index) => Container(
                  width: 200,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 120,
                        decoration: BoxDecoration(color: const Color(0xFF185FA5).withOpacity(0.2), borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
                        child: const Center(child: Icon(Icons.home_work_rounded, size: 48, color: Color(0xFF185FA5))),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('\$${(index + 1) * 150},000', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF185FA5))),
                            Text('Property ${index + 1}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                            const Row(children: [Icon(Icons.location_on, size: 12, color: Colors.grey), Text('Karachi, Pakistan', style: TextStyle(fontSize: 12, color: Colors.grey))]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Nearby Properties', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                child: Row(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(color: const Color(0xFF185FA5).withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.apartment, size: 36, color: Color(0xFF185FA5)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Apartment ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const Text('Karachi, Pakistan', style: TextStyle(color: Colors.grey, fontSize: 13)),
                          Text('\$${(index + 1) * 80},000', style: const TextStyle(color: Color(0xFF185FA5), fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const Icon(Icons.favorite_border, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF185FA5),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}