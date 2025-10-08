import 'package:flutter/material.dart';

class Design extends StatefulWidget {
  const Design({super.key});

  @override
  State<Design> createState() => _DesignState();
}

class _DesignState extends State<Design> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<Map<String, dynamic>> _earning = [];
  List<Map<String, dynamic>> _expense = [];

  double get totalExpense => _expense.fold(0, (sum, item) => sum+item['amount']);
  double get totalEarning => _earning.fold(0, (sum, item) => sum+item['amount']);
  double get balance => totalEarning - totalExpense;

  void _deleteEntry(int index, bool isEarning) {
    setState(() {
      if (isEarning) {
        _earning.removeAt(index);
      } else {
        _expense.removeAt(index);
      }
    });
  }

  Widget _buildList(List<Map<String, dynamic>> items, Color color, bool isEarning){
    return ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index){
          return Dismissible(
            key: UniqueKey(),
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 20),
              child: Icon(Icons.delete, color: Colors.white),
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (direction) {
              _deleteEntry(index, isEarning);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Entry deleted')),
              );
            },
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.2),
                  child: Icon(isEarning ? Icons.arrow_upward : Icons.arrow_downward, color: color),
                ),
                title: Text(items[index]['title']),
                subtitle: Text(items[index]['date'].toString()),
                trailing: Text(
                  '৳ ${(items[index]['amount'])}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
          );

        }
    );
  }
  
  void _addEntry(String title, double amount, DateTime date, bool isEarning){
    setState(() {
      if(isEarning){
        _earning.add({'title': title,'amount': amount,'date': date,});
      }
      else{
        _expense.add({'title': title,'amount': amount,'date': date,});
      }
    });
  }



  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _showFloatingActionButton(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  Navigator.pop(context);
                  _showForm(isEarning: true);
                },
                child: Text(
                  'Add Earning',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  Navigator.pop(context);
                  _showForm(isEarning: false);

                },
                child: Text(
                  'Add Expense',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }




  void _showForm({required bool isEarning}) {
    TextEditingController titleController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    DateTime entryDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text(
                isEarning ? 'Add Earning' : 'Add Expense',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'title',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10,),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10,),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isEarning ? Colors.green : Colors.red,
                    ),
                    onPressed: (){
                      if(titleController.text.isNotEmpty && amountController.text.isNotEmpty){
                        _addEntry(titleController.text, double.parse(amountController.text), entryDate, isEarning);
                        Navigator.pop(context);
                      }

                    }, child: Text(isEarning ? 'Add Earning' : 'Add Expense', style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),)),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          title: const Center(
            child: Text(
              'Money Management',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white,
            indicatorColor: Colors.white,
            tabs: const [
              Tab(
                text: 'Earning',
                icon: Icon(Icons.arrow_upward, color: Colors.white),
              ),
              Tab(
                text: 'Expense',
                icon: Icon(Icons.arrow_downward, color: Colors.white),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Row(
              children: [
                _buildSummaryCard(
                  title: 'Earning',
                  value: totalEarning,
                  color: Colors.green,
                ),
                _buildSummaryCard(
                  title: 'Expense',
                  value: totalExpense,
                  color: Colors.red,
                ),
                _buildSummaryCard(
                  title: 'Balance',
                  value: balance,
                  color: Colors.blue,
                ),
              ],
            ),
            SizedBox(height: 20,),

            Expanded(
              child: TabBarView(
                  controller: _tabController,
                  children: [
                _buildList(_earning, Colors.green, true),
                _buildList(_expense, Colors.red, false),
              ]),
            )
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showFloatingActionButton(context),
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}

Widget _buildSummaryCard({
  required String title,
  required double value,
  required Color color,

}) {
  return Expanded(
    child: Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            SizedBox(height: 15),
            Text(title, style: TextStyle(fontSize: 18, color: Colors.black)),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


