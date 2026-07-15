import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/job_status.dart';

class StatusPipeline extends StatelessWidget {
  final String currentStatus;

  const StatusPipeline({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    if (currentStatus == JobStatus.rejected) {
      return _buildRejectedState();
    }

    final List<String> pipeline = [
      JobStatus.saved,
      JobStatus.applied,
      JobStatus.interview,
      JobStatus.offer,
    ];

    int currentIndex = pipeline.indexOf(currentStatus);
    if (currentIndex == -1) currentIndex = 0;

    return Row(
      children: List.generate(pipeline.length, (index) {
        final bool isCompleted = index <= currentIndex;
        final bool isLast = index == pipeline.length - 1;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.success : AppColors.border,
                  shape: BoxShape.circle,
                  border: isCompleted
                      ? null
                      : Border.all(color: AppColors.border, width: 2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    height: 2,
                    color: index < currentIndex
                        ? AppColors.success
                        : AppColors.border,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildRejectedState() {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: const BoxDecoration(
            color: AppColors.error,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.error, AppColors.border],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
