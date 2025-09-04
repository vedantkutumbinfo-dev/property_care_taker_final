import 'package:flutter/material.dart';

class ShareQrPage extends StatefulWidget {
  const ShareQrPage({super.key});

  @override
  State<ShareQrPage> createState() => _ShareQrPageState();
}

class _ShareQrPageState extends State<ShareQrPage> {

  bool isEditing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(31, 177, 152, 1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "SHARE QR",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              "Upload QR",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Builder(
              builder:
                  (context) => Container(
                    color: const Color.fromRGBO(31, 177, 152, 1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Back arrow (aligned left)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Icon(
                              Icons.arrow_back,
                              size: 30,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // Title (centered)
                        const Align(
                          alignment: Alignment.center,
                          child: Text(
                            'PROFILE',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        // EDIT/SAVE button (aligned right)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              if (isEditing) {
                                //await _updateQr();
                              }
                              setState(() {
                                isEditing = !isEditing;
                              });
                            },
                            child: Text(
                              isEditing ? 'SAVE' : 'EDIT',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            ),
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Main card
                  Container(
                    width: MediaQuery.of(context).size.width * 0.85,
                    margin: const EdgeInsets.only(top: 50),
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color.fromRGBO(31, 177, 152, 1),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 40), // space for avatar overlap
            
                        const Text(
                          "Manish Shelatwkar",
                          style: TextStyle( fontSize: 16, fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,),
                        ),
                        const SizedBox(height: 6),
            
                        // UPI ID row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text("UPI ID: 8888888888@paytm "),
                            Text(
                              "Copy",
                              style: TextStyle(
                                color: Color.fromRGBO(31, 177, 152, 1),
            
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
            
                        const Text("Paytm: 8888888888"),
            
                        const SizedBox(height: 20),
            
                        // QR Image
                        SizedBox(
                          width: 180,
                          height: 180,
                          child: Image.asset("assets/images/qrUpdate.png"),
                        ),
            
                        const SizedBox(height: 12),
                        const Text(
                          "Payments made to this QR through Paytm, GPay, PhonePe, or any other UPI app\n"
                          "will be received in your linked bank account (Paytm Payments bank - 2975).",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
            
                        const SizedBox(height: 20),
            
                        // Share QR button
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color.fromRGBO(31, 177, 152, 1),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () {},
                          icon: const Icon(
                            Icons.share,
                            size: 16,
                            color: Color.fromRGBO(31, 177, 152, 1),
                          ),
                          label: const Text(
                            "Share QR",
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              color: Color.fromRGBO(31, 177, 152, 1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            
                  // Avatar on top of card
                  Positioned(
                    top: 20,
                    left: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 32,
                        backgroundImage: AssetImage("assets/images/profilePic.png"),
                      ),
                    ),
                  ),
            
                  // Primary Account & Delete outside the card
                  Positioned(
                    top: 20,
                    left: 20,
                    right: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          "Primary Account",
                          style: TextStyle(
                            color: Color.fromRGBO(31, 177, 152, 1),
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          "Delete",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            
                ),
          ],
        ),
      )
    );
  }
}
