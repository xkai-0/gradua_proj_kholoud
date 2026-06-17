import 'package:flutter/material.dart';
import '../../data/models/report_details_model.dart';
import 'detail_card.dart';

/// بطاقة تعرض معلومات البلاغ الأساسية (الرقم، النوع، الحالة، الوصف).
class ReportInfoCard extends StatelessWidget {
  final ReportDetailsModel report;

  const ReportInfoCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return DetailCard(
      title: 'معلومات البلاغ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailRowItem(
            label: 'رقم البلاغ',
            value: report.reportNumber.toString(),
          ),
          DetailRowItem(label: 'نوع العمل', value: report.type),
          DetailRowItem(label: 'الحالة', value: report.status),
          const Divider(),
          const Text('الوصف', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            report.description.isNotEmpty
                ? report.description
                : 'لا يوجد وصف مضاف من قبل المواطن.',
            style: const TextStyle(height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// بطاقة تعرض الموقع الجغرافي (المربع والمنطقة) لبلاغ.
class LocationCard extends StatelessWidget {
  final ReportDetailsModel report;

  const LocationCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return DetailCard(
      title: 'موقع البلاغ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailRowItem(label: 'المربع الجغرافي', value: report.square),
          DetailRowItem(label: 'المنطقة', value: report.area),
        ],
      ),
    );
  }
}

/// بطاقة تعرض صورة البلاغ الأصلية.
class ReportImageCard extends StatelessWidget {
  final String imageUrl;

  const ReportImageCard({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return DetailCard(
      title: 'صورة البلاغ الأصلية',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child:
            imageUrl.isNotEmpty
                ? GestureDetector(
                  onTap: () => _showImagePreview(context, imageUrl),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Stack(
                      children: [
                        Image.network(
                          imageUrl,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20.0),
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                        ),
                        Positioned(
                          bottom: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.fullscreen,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                : const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.image_not_supported_outlined,
                          size: 50,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text(
                          "لا توجد صورة متوفرة لهذا البلاغ",
                          style: TextStyle(color: Color(0xFF616161)),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }

  /// يعرض صورة مكبرة في صندوق حوار.
  void _showImagePreview(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(10),
            child: Stack(
              alignment: Alignment.center,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.5,
                    maxScale: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder:
                            (context, error, stackTrace) => const Icon(
                              Icons.broken_image,
                              color: Colors.white,
                              size: 50,
                            ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
