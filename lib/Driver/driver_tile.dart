import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class DriverTile extends StatefulWidget {
  final String imagepath;
  final String name;
  final String subname;
  final bool isOnline;
  final String carname;
  final String carimage;
  final String estimatetime;
  final String text;
  final IconData icon;
  final bool isLoading;
  final void Function()? onTap;

  const DriverTile({
    super.key,
    required this.imagepath,
    required this.name,
    required this.subname,
    required this.isOnline,
    required this.carname,
    required this.estimatetime,
    required this.carimage,
    required this.text,
    required this.icon,
    this.isLoading = false,
    required this.onTap,
  });

  @override
  State<DriverTile> createState() => _DriverTileState();
}

class _DriverTileState extends State<DriverTile> {
  bool _isProfileImageLoaded = false;
  bool _isCarImageLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: widget.isLoading
                      ? Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        )
                      : Stack(
                          children: [
                            if (!_isProfileImageLoaded)
                              Shimmer.fromColors(
                                baseColor: Colors.grey.shade300,
                                highlightColor: Colors.grey.shade100,
                                child: Container(
                                  height: 60,
                                  width: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            Image.network(
                              widget.imagepath,
                              height: 60,
                              width: 60,
                              fit: BoxFit.cover,
                              frameBuilder:
                                  (
                                    context,
                                    child,
                                    frame,
                                    wasSynchronouslyLoaded,
                                  ) {
                                    if (frame != null &&
                                        !_isProfileImageLoaded) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            if (mounted) {
                                              setState(() {
                                                _isProfileImageLoaded = true;
                                              });
                                            }
                                          });
                                    }
                                    return child;
                                  },
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.person, size: 40),
                            ),
                          ],
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: widget.isLoading
                      ? Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 14,
                                width: 100,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 5),
                              Container(
                                height: 12,
                                width: 60,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  widget.subname,
                                  style: TextStyle(color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                            Text(
                              widget.isOnline
                                  ? '🟢 Driver is online'
                                  : '🔴 Driver is offline',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                ),
              ],
            ),
            Container(
              height: 100,
              width: double.infinity,
              child: widget.isLoading
                  ? Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        if (!_isCarImageLoaded)
                          Shimmer.fromColors(
                            baseColor: Colors.grey.shade300,
                            highlightColor: Colors.grey.shade100,
                            child: Container(
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        Center(
                          child: Image.network(
                            widget.carimage,
                            fit: BoxFit.contain,
                            frameBuilder:
                                (
                                  context,
                                  child,
                                  frame,
                                  wasSynchronouslyLoaded,
                                ) {
                                  if (frame != null && !_isCarImageLoaded) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          if (mounted) {
                                            setState(() {
                                              _isCarImageLoaded = true;
                                            });
                                          }
                                        });
                                  }
                                  return child;
                                },
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.car_crash, size: 80),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: widget.isLoading
                      ? Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 14,
                                    width: 100,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 12,
                                    width: 80,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                              Container(
                                height: 40,
                                width: 100,
                                decoration: BoxDecoration(
                                  color: Colors.grey,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.carname,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        widget.icon,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        widget.estimatetime,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: widget.onTap,
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.deepOrange,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(child: Text(widget.text)),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
