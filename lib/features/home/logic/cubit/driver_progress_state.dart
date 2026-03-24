import 'package:delivery/features/home/data/models/cancel_reasons_model.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/driver_progress_model.dart';

/// Base state for delivery progress
abstract class DriverProgressState extends Equatable {
  const DriverProgressState();
  
  @override
  List<Object?> get props => [];
}

/// Initial state
class DriverProgressInitial extends DriverProgressState {
  const DriverProgressInitial();
}

/// Loading state
class DriverProgressLoading extends DriverProgressState {
  const DriverProgressLoading();
}

/// Loaded state with data
class DriverProgressLoaded extends DriverProgressState {
  final DriverProgressModel progressData;
  
  const DriverProgressLoaded(this.progressData);
  
  @override
  List<Object?> get props => [progressData];
}

/// Error state
class DriverProgressError extends DriverProgressState {
  final String message;
  
  const DriverProgressError(this.message);
  
  @override
  List<Object?> get props => [message];
}

/// cancellation reasons state
class CancellationReasonsLoading extends DriverProgressState {
  const CancellationReasonsLoading();
}
class CancellationReasonsLoaded extends DriverProgressState {
  final List<CancelReason> reasons;

  const CancellationReasonsLoaded(this.reasons);

  @override
  List<Object?> get props => [reasons];
}
class CancellationReasonsFailure extends DriverProgressState {
  final String message;

  const CancellationReasonsFailure(this.message);

  @override
  List<Object?> get props => [message];
}