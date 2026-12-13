import 'package:material_ui/material_ui.dart';
import '../core/constants.dart';
import '../core/brand_system.dart';

/// Enhanced Error Handling
/// Provides better error UI and recovery options

/// Error Types for better classification
enum ErrorType {
  network,
  server,
  authentication,
  validation,
  notFound,
  permission,
  timeout,
  unknown,
}

/// Error Severity Levels
enum ErrorSeverity {
  info,
  warning,
  error,
  critical,
}

/// App Error Class
class AppError {
  final String message;
  final String? technicalDetails;
  final ErrorType type;
  final ErrorSeverity severity;
  final VoidCallback? onRetry;
  final String? actionLabel;
  final VoidCallback? onAction;

  AppError({
    required this.message,
    this.technicalDetails,
    this.type = ErrorType.unknown,
    this.severity = ErrorSeverity.error,
    this.onRetry,
    this.actionLabel,
    this.onAction,
  });

  /// Create error from exception
  factory AppError.fromException(Object error, {VoidCallback? onRetry}) {
    if (error.toString().contains('SocketException') ||
        error.toString().contains('NetworkException')) {
      return AppError(
        message: 'لا يوجد اتصال بالإنترنت',
        technicalDetails: error.toString(),
        type: ErrorType.network,
        severity: ErrorSeverity.warning,
        onRetry: onRetry,
        actionLabel: 'إعادة المحاولة',
      );
    } else if (error.toString().contains('TimeoutException')) {
      return AppError(
        message: 'انتهت مهلة الاتصال',
        technicalDetails: error.toString(),
        type: ErrorType.timeout,
        severity: ErrorSeverity.warning,
        onRetry: onRetry,
        actionLabel: 'إعادة المحاولة',
      );
    } else if (error.toString().contains('401') ||
        error.toString().contains('Unauthorized')) {
      return AppError(
        message: 'انتهت صلاحية الجلسة',
        technicalDetails: error.toString(),
        type: ErrorType.authentication,
        severity: ErrorSeverity.error,
        actionLabel: 'تسجيل الدخول',
      );
    } else if (error.toString().contains('404')) {
      return AppError(
        message: 'العنصر المطلوب غير موجود',
        technicalDetails: error.toString(),
        type: ErrorType.notFound,
        severity: ErrorSeverity.warning,
      );
    } else if (error.toString().contains('403') ||
        error.toString().contains('Forbidden')) {
      return AppError(
        message: 'ليس لديك صلاحية للوصول',
        technicalDetails: error.toString(),
        type: ErrorType.permission,
        severity: ErrorSeverity.error,
      );
    } else if (error.toString().contains('500') ||
        error.toString().contains('502') ||
        error.toString().contains('503')) {
      return AppError(
        message: 'مشكلة في الخادم',
        technicalDetails: error.toString(),
        type: ErrorType.server,
        severity: ErrorSeverity.error,
        onRetry: onRetry,
        actionLabel: 'إعادة المحاولة',
      );
    }

    return AppError(
      message: 'حدث خطأ غير متوقع',
      technicalDetails: error.toString(),
      type: ErrorType.unknown,
      severity: ErrorSeverity.error,
      onRetry: onRetry,
    );
  }

  /// Get icon for error type
  IconData get icon {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off_rounded;
      case ErrorType.server:
        return Icons.cloud_off_rounded;
      case ErrorType.authentication:
        return Icons.lock_rounded;
      case ErrorType.validation:
        return Icons.warning_rounded;
      case ErrorType.notFound:
        return Icons.search_off_rounded;
      case ErrorType.permission:
        return Icons.block_rounded;
      case ErrorType.timeout:
        return Icons.hourglass_empty_rounded;
      case ErrorType.unknown:
        return Icons.error_outline_rounded;
    }
  }

  /// Get color for severity
  Color getColor(BuildContext context) {
    switch (severity) {
      case ErrorSeverity.info:
        return Theme.of(context).colorScheme.primary;
      case ErrorSeverity.warning:
        return Theme.of(context).colorScheme.tertiary;
      case ErrorSeverity.error:
        return Theme.of(context).colorScheme.error;
      case ErrorSeverity.critical:
        return Colors.red.shade900;
    }
  }
}

class ErrorHandler {
  /// Show error dialog with actions
  static Future<void> showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
    String? technicalDetails,
    VoidCallback? onRetry,
    VoidCallback? onReport,
    VoidCallback? onDismiss,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
              size: 28,
            ),
            SizedBox(width: BrandSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeights.bold,
                    ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (technicalDetails != null) ...[
                SizedBox(height: BrandSpacing.lg),
                Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      'تفاصيل تقنية',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(BrandSpacing.md),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(BrandRadius.md),
                        ),
                        child: SelectableText(
                          technicalDetails,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (onReport != null)
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onReport();
              },
              icon: Icon(Icons.bug_report_outlined, size: 18),
              label: Text('إبلاغ'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.tertiary,
              ),
            ),
          if (onRetry != null)
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              icon: Icon(Icons.refresh_rounded, size: 18),
              label: Text('إعادة المحاولة'),
            ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDismiss?.call();
            },
            child: Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar
  static void showErrorSnackbar(
    BuildContext context, {
    required String message,
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: BrandSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontWeight: FontWeights.medium),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        action: onRetry != null
            ? SnackBarAction(
                label: 'إعادة',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  /// Show success snackbar
  static void showSuccessSnackbar(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 2),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: BrandSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontWeight: FontWeights.medium),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        duration: duration,
      ),
    );
  }

  /// Show warning snackbar
  static void showWarningSnackbar(
    BuildContext context, {
    required String message,
    VoidCallback? onAction,
    String? actionLabel,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.warning_rounded,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: BrandSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontWeight: FontWeights.medium),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        action: onAction != null
            ? SnackBarAction(
                label: actionLabel ?? 'عرض',
                textColor: Colors.white,
                onPressed: onAction,
              )
            : null,
      ),
    );
  }

  /// Show AppError
  static void showAppError(
    BuildContext context,
    AppError error, {
    bool useDialog = false,
  }) {
    if (useDialog) {
      showErrorDialog(
        context,
        title: _getTitleForErrorType(error.type),
        message: error.message,
        technicalDetails: error.technicalDetails,
        onRetry: error.onRetry,
      );
    } else {
      showErrorSnackbar(
        context,
        message: error.message,
        onRetry: error.onRetry,
      );
    }
  }

  static String _getTitleForErrorType(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return 'مشكلة في الاتصال';
      case ErrorType.server:
        return 'مشكلة في الخادم';
      case ErrorType.authentication:
        return 'مشكلة في المصادقة';
      case ErrorType.validation:
        return 'بيانات غير صحيحة';
      case ErrorType.notFound:
        return 'غير موجود';
      case ErrorType.permission:
        return 'غير مصرح';
      case ErrorType.timeout:
        return 'انتهت المهلة';
      case ErrorType.unknown:
        return 'حدث خطأ';
    }
  }
}

/// Enhanced Error Widget
class PremiumErrorWidget extends StatelessWidget {
  const PremiumErrorWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.stackTrace,
    this.showDetails = false,
  });

  final Object error;
  final VoidCallback? onRetry;
  final StackTrace? stackTrace;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final appError = error is AppError
        ? error as AppError
        : AppError.fromException(error, onRetry: onRetry);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(BrandSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error Icon with animation
            TweenAnimationBuilder<double>(
              duration: BrandAnimations.durationMedium,
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, child) => Transform.scale(
                scale: 0.8 + (value * 0.2),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              ),
              child: Container(
                padding: EdgeInsets.all(BrandSpacing.xl),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      appError.getColor(context).withValues(alpha: 0.15),
                      appError.getColor(context).withValues(alpha: 0.05),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  appError.icon,
                  size: 72,
                  color: appError.getColor(context),
                ),
              ),
            ),
            
            SizedBox(height: BrandSpacing.xl),
            
            // Error Title
            Text(
              ErrorHandler._getTitleForErrorType(appError.type),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeights.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: BrandSpacing.sm),
            
            // Error Message
            Text(
              appError.message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            
            // Technical Details (expandable)
            if (showDetails && appError.technicalDetails != null) ...[
              SizedBox(height: BrandSpacing.lg),
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  title: Text(
                    'تفاصيل تقنية',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  children: [
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      padding: EdgeInsets.all(BrandSpacing.md),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(BrandRadius.md),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          appError.technicalDetails!,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            if (stackTrace != null && showDetails) ...[
              SizedBox(height: BrandSpacing.md),
              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  title: Text(
                    'Stack Trace',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  children: [
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      padding: EdgeInsets.all(BrandSpacing.md),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(BrandRadius.md),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          stackTrace.toString(),
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 9,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            SizedBox(height: BrandSpacing.xl),
            
            // Actions
            if (appError.onRetry != null || appError.onAction != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (appError.onRetry != null)
                    FilledButton.icon(
                      onPressed: appError.onRetry,
                      icon: Icon(Icons.refresh_rounded),
                      label: Text(appError.actionLabel ?? 'إعادة المحاولة'),
                    ),
                  if (appError.onRetry != null && appError.onAction != null)
                    SizedBox(width: BrandSpacing.sm),
                  if (appError.onAction != null)
                    OutlinedButton.icon(
                      onPressed: appError.onAction,
                      icon: Icon(Icons.arrow_forward_rounded),
                      label: Text(appError.actionLabel ?? 'عرض'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
