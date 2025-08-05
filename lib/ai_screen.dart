import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  late final GeminiModel = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash',

    //* system Instruction
    // systemInstruction: Content.text(
    //   "You are BurgerBuddy, a helpful and friendly chatbot for a burger app. Your goal is to answer questions about the menu, take orders, and provide information about the app's services. Keep your answers concise and engaging. Your menu includes: Ordinary Burger, Burger with Meat, Bombay Blast, Smoky Chipotle, Spiced Paneer, Sunrise Supreme. There is a special coupon code SIMAR55555 for \$10,900 worth of discount.",
    // ),
  );

  final TextEditingController textcontroller = TextEditingController();

  bool isLoading = false;

  final List<Map<String, String>> message = [];

  @override
  void dispose() {
    // TODO: implement dispose
    textcontroller.dispose();
    super.dispose();
  }

  Future<void> UserQuery() async {
    final UserIput = textcontroller.text.trim();
    textcontroller.clear();

    if (UserIput.isEmpty) {
      Get.snackbar(
        'Cannot Submit Empty Field',
        'Pls add Some content Before sending',
      );
      return;
    }
    setState(() {
      message.add({'role': 'user', 'text': UserIput});
      isLoading = true;
    });

    try {
      final prompt = [Content.text(UserIput)];
      final response = await GeminiModel.generateContent(prompt);

      setState(() {
        message.add({'role': 'ai', 'text': response.text ?? 'No Response'});
        isLoading = false;
      });
    } catch (e) {
      print('Gemini Error $e');
      setState(() {
        message.add({'role': 'ai', 'text': 'Something went Wrong'});
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomSheet: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TextField(
                controller: textcontroller,
                decoration: InputDecoration(
                  hintText: "Type your message",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 10.0,
                  ),
                ),
                onSubmitted: (value) => UserQuery(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: FloatingActionButton(
                onPressed: isLoading ? null : UserQuery,
                tooltip: 'Send message',
                child: const Icon(Icons.send),
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        centerTitle: true,
        title: Text('FireBase Ai Logic SDk'),
        elevation: 7,
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: message.length,
              itemBuilder: (context, index) {
                final query = message[index];
                final isUser = query['role'] == 'user';
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Color(0XFFe3e3e3)
                            : Colors.deepOrangeAccent,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        query['text'] ?? '',
                        style: TextStyle(
                          fontSize: 15,
                          color: isUser ? Colors.black : Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
         // const sizedBox(height: 20),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
