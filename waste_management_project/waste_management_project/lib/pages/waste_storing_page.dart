import 'package:flutter/material.dart';
import '../widgets/custom_appbar.dart';

class WasteStoringPage extends StatelessWidget {
  final List<Map<String, String>> storingTips = [
    {
      "en": "1. Store dry waste (paper, plastics, cardboard) separately in a clean container.",
      "hi": "1. सूखा कचरा (कागज़, प्लास्टिक, गत्ता) अलग साफ़ डिब्बे में रखें।"
    },
    {
      "en": "2. Keep wet waste (food, kitchen scraps) in a covered bin to avoid smell and insects.",
      "hi": "2. गीला कचरा (खाना, रसोई का बचा हुआ) ढके हुए डिब्बे में रखें ताकि बदबू और कीड़े न हों।"
    },
    {
      "en": "3. Hazardous waste (batteries, chemicals, paints) must be stored away from children.",
      "hi": "3. खतरनाक कचरा (बैटरी, रसायन, पेंट) बच्चों की पहुंच से दूर रखें।"
    },
    {
      "en": "4. Label and store e-waste (old mobiles, chargers, electronics) before sending for recycling.",
      "hi": "4. ई-कचरे (पुराने मोबाइल, चार्जर, इलेक्ट्रॉनिक सामान) को लेबल करके सुरक्षित रखें और रीसाइक्लिंग में भेजें।"
    },
    {
      "en": "5. Always use color-coded bins: Green for wet waste, Blue for dry waste, Red for hazardous waste.",
      "hi": "5. हमेशा रंगीन डिब्बों का उपयोग करें: हरा डिब्बा गीले कचरे के लिए, नीला डिब्बा सूखे कचरे के लिए, लाल डिब्बा खतरनाक कचरे के लिए।"
    },
    {
      "en": "6. Ensure sharp objects like glass or metal are wrapped before disposal.",
      "hi": "6. कांच या धातु जैसी नुकीली चीजों को फेंकने से पहले लपेटें।"
    },
    {
      "en": "7. Reuse containers, bottles, and jars whenever possible to reduce waste.",
      "hi": "7. डिब्बे, बोतलें और जार को दोबारा इस्तेमाल करें ताकि कचरा कम हो।"
    },
    {
      "en": "8. Keep a separate bin for medical waste (syringes, masks, medicines).",
      "hi": "8. मेडिकल कचरे (सीरिंज, मास्क, दवाइयाँ) के लिए अलग डिब्बा रखें।"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar("Waste Storing"),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: storingTips.length,
          itemBuilder: (context, index) {
            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      storingTips[index]["en"]!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      storingTips[index]["hi"]!,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
