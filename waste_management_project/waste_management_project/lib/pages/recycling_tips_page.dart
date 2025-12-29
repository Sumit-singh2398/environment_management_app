import 'package:flutter/material.dart';
import '../widgets/custom_appbar.dart';

class RecyclingTipsPage extends StatelessWidget {
  final List<Map<String, String>> tips = [
    {
      "en": "1. Segregate waste into dry and wet before disposal.",
      "hi": "1. कचरे को फेंकने से पहले सूखा और गीला अलग करें।"
    },
    {
      "en": "2. Recycle plastic bottles, glass jars, and metal cans.",
      "hi": "2. प्लास्टिक बोतलें, कांच के जार और धातु के डिब्बों को रीसायकल करें।"
    },
    {
      "en": "3. Compost kitchen waste such as vegetable peels and leftovers.",
      "hi": "3. रसोई का कचरा जैसे सब्ज़ी के छिलके और बचा हुआ खाना खाद बनाएं।"
    },
    {
      "en": "4. Avoid single-use plastics like straws and plastic bags.",
      "hi": "4. एक बार उपयोग होने वाले प्लास्टिक जैसे स्ट्रॉ और प्लास्टिक बैग का उपयोग न करें।"
    },
    {
      "en": "5. Donate old clothes and usable items instead of throwing them away.",
      "hi": "5. पुराने कपड़े और उपयोगी सामान फेंकने के बजाय दान करें।"
    },
    {
      "en": "6. Use reusable shopping bags, bottles, and containers.",
      "hi": "6. बार-बार इस्तेमाल होने वाले बैग, बोतलें और डिब्बों का उपयोग करें।"
    },
    {
      "en": "7. Separate e-waste (mobiles, chargers, electronics) and send it to recycling centers.",
      "hi": "7. ई-कचरा (मोबाइल, चार्जर, इलेक्ट्रॉनिक सामान) अलग करें और रीसायकल केंद्र में भेजें।"
    },
    {
      "en": "8. Reuse paper by writing on both sides or making notepads.",
      "hi": "8. कागज का पुनः उपयोग करें जैसे दोनों तरफ लिखना या नोटबुक बनाना।"
    },
    {
      "en": "9. Collect rainwater and use it for gardening instead of wasting it.",
      "hi": "9. वर्षा का पानी इकट्ठा करें और बगीचे में उपयोग करें, इसे बर्बाद न करें।"
    },
    {
      "en": "10. Repair and reuse broken household items instead of buying new ones.",
      "hi": "10. टूटे हुए घरेलू सामान को मरम्मत करके पुनः उपयोग करें, नया न खरीदें।"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar("Recycling Tips"),
      body: ListView.builder(
        itemCount: tips.length,
        itemBuilder: (context, index) => Card(
          margin: EdgeInsets.all(8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tips[index]["en"]!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  tips[index]["hi"]!,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
