# Traffic Racer 3D

यह Godot 4.3 का शुरुआती 3D traffic-racing prototype है।

## GitHub से APK बनाना
1. इस ZIP को extract करें।
2. ZIP के अंदर की सभी फाइलें और `.github` folder अपनी GitHub repository के root में upload करें।
3. Commit changes करें।
4. GitHub repository में Actions खोलें।
5. `Build Traffic Racer 3D Android APK` workflow का run पूरा होने दें।
6. सफल होने पर run के नीचे Artifacts में `Traffic-Racer-3D-Android-APK` डाउनलोड करें।

## Controls
- स्क्रीन के ◀ और ▶ बटन से lane बदलें।
- PC पर Left/Right या A/D keys काम करती हैं।

## जरूरी सूचना
यह starter prototype है, production-tested game नहीं। APK build के लिए GitHub Actions में Godot 4.3 CI container, matching export templates और Android SDK इस्तेमाल होते हैं। सफल build की गारंटी नहीं दी जा सकती; अगर runner image या Android SDK में बदलाव हो तो workflow को अपडेट करना पड़ सकता है।
