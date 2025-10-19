// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:aqa_app/App_Colors.dart';

// class AppUtils {
  
//   static Widget buildInfoRow(IconData icon, String label, String value, {required int fontSize}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 18),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(
//                 fontSize: 10,
//                 color: const Color.fromARGB(255, 2, 2, 2),
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: GoogleFonts.poppins(
//                 fontSize: 10,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textColor,
//               ),
//               textAlign: TextAlign.end,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }


  
// }


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aqa_app/App_Colors.dart';

class AppUtils {
  static Widget buildInfoRow(IconData icon, String label, String value, {required double fontSize}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$label:',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                color: const Color.fromARGB(255, 2, 2, 2),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  static List<Map<String, dynamic>> getUniquePhases(List<Map<String, dynamic>> phases) {
    final uniqueMap = <String, Map<String, dynamic>>{};
    for (var phase in phases) {
      uniqueMap[phase['nom'] as String] = phase;
    }
    return uniqueMap.values.toList();
  }
}