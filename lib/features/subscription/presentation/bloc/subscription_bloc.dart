import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/plan.dart';
import '../../data/models/subscription.dart';
import '../../data/models/user_limits.dart';
import '../../data/repositories/subscription_repository.dart';
import 'subscription_event.dart';
import 'subscription_state.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final SubscriptionRepository _repository;
  Timer? _pollingTimer;

  // Cache for combined state
  List<Plan>? _cachedPlans;
  Subscription? _cachedSubscription;
  UserLimits? _cachedLimits;

  SubscriptionBloc({required SubscriptionRepository repository})
      : _repository = repository,
        super(SubscriptionInitial()) {
    on<LoadPlans>(_onLoadPlans);
    on<LoadCurrentSubscription>(_onLoadCurrentSubscription);
    on<LoadSubscriptionPageData>(_onLoadSubscriptionPageData);
    on<LoadUserLimits>(_onLoadUserLimits);
    on<CreateCheckout>(_onCreateCheckout);
    on<CancelSubscription>(_onCancelSubscription);
    on<UndoCancellation>(_onUndoCancellation);
    on<ScheduleDowngrade>(_onScheduleDowngrade);
    on<CancelDowngrade>(_onCancelDowngrade);
    on<CheckPaymentStatus>(_onCheckPaymentStatus);
    on<StartPaymentPolling>(_onStartPaymentPolling);
    on<StopPaymentPolling>(_onStopPaymentPolling);
    on<LoadPaymentHistory>(_onLoadPaymentHistory);
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }

  /// Load both plans and subscription data in parallel
  Future<void> _onLoadSubscriptionPageData(
    LoadSubscriptionPageData event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      // Load both in parallel
      final plansResponseFuture = _repository.getPlans();
      final subscriptionResponseFuture = _repository.getCurrentSubscription();

      final plansResponse = await plansResponseFuture;
      final subscriptionResponse = await subscriptionResponseFuture;

      if (plansResponse.success && plansResponse.data != null) {
        _cachedPlans = plansResponse.data;
      }

      if (subscriptionResponse.success && subscriptionResponse.data != null) {
        final data = subscriptionResponse.data!;
        _cachedSubscription = data.subscription;
        _cachedLimits = data.limits;
      }

      if (_cachedPlans != null && _cachedLimits != null) {
        emit(SubscriptionDataLoaded(
          plans: _cachedPlans!,
          subscription: _cachedSubscription,
          limits: _cachedLimits!,
        ));
      } else if (_cachedPlans == null) {
        emit(SubscriptionError(
          message: plansResponse.message ?? 'Failed to load plans',
        ));
      } else {
        emit(SubscriptionError(
          message:
              subscriptionResponse.message ?? 'Failed to load subscription',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onLoadPlans(
    LoadPlans event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      final response = await _repository.getPlans();
      if (response.success && response.data != null) {
        _cachedPlans = response.data!;
        emit(PlansLoaded(plans: response.data!));
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to load plans',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onLoadCurrentSubscription(
    LoadCurrentSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    // Don't emit loading if we have cached data
    final currentState = state;
    if (currentState is! SubscriptionDataLoaded) {
      emit(SubscriptionLoading());
    }

    try {
      final response = await _repository.getCurrentSubscription();
      if (response.success && response.data != null) {
        _cachedSubscription = response.data!.subscription;
        _cachedLimits = response.data!.limits;

        // If we have plans cached, emit combined state
        if (_cachedPlans != null) {
          emit(SubscriptionDataLoaded(
            plans: _cachedPlans!,
            subscription: _cachedSubscription,
            limits: _cachedLimits!,
          ));
        } else {
          emit(CurrentSubscriptionLoaded(
            subscription: response.data!.subscription,
            limits: response.data!.limits,
          ));
        }
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to load subscription',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onLoadUserLimits(
    LoadUserLimits event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      final response = await _repository.getUserLimits();
      if (response.success && response.data != null) {
        final currentState = state;
        if (currentState is CurrentSubscriptionLoaded) {
          emit(CurrentSubscriptionLoaded(
            subscription: currentState.subscription,
            limits: response.data!,
          ));
        } else {
          emit(CurrentSubscriptionLoaded(
            limits: response.data!,
          ));
        }
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to load limits',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onCreateCheckout(
    CreateCheckout event,
    Emitter<SubscriptionState> emit,
  ) async {
    // Show loading in the combined state if available
    final currentState = state;
    if (currentState is SubscriptionDataLoaded) {
      emit(currentState.copyWith(isLoadingCheckout: true));
    } else {
      emit(SubscriptionLoading());
    }

    try {
      final response = await _repository.createCheckout(
        planId: event.planId,
        billingCycle: event.billingCycle,
      );
      if (response.success && response.data != null) {
        emit(CheckoutCreated(
          checkoutUrl: response.data!.checkoutUrl,
          chargeId: response.data!.chargeId,
        ));
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to create checkout',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onCancelSubscription(
    CancelSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      final response = await _repository.cancelSubscription();
      if (response.success && response.data != null) {
        await _onLoadCurrentSubscription(
          const LoadCurrentSubscription(),
          emit,
        );
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to cancel subscription',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onUndoCancellation(
    UndoCancellation event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      final response = await _repository.undoCancellation();
      if (response.success && response.data != null) {
        await _onLoadCurrentSubscription(
          const LoadCurrentSubscription(),
          emit,
        );
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to undo cancellation',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onScheduleDowngrade(
    ScheduleDowngrade event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      final response = await _repository.scheduleDowngrade(
        planId: event.planId,
        billingCycle: event.billingCycle,
      );
      if (response.success && response.data != null) {
        await _onLoadCurrentSubscription(
          const LoadCurrentSubscription(),
          emit,
        );
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to schedule downgrade',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onCancelDowngrade(
    CancelDowngrade event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      final response = await _repository.cancelDowngrade();
      if (response.success && response.data != null) {
        await _onLoadCurrentSubscription(
          const LoadCurrentSubscription(),
          emit,
        );
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to cancel downgrade',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  Future<void> _onCheckPaymentStatus(
    CheckPaymentStatus event,
    Emitter<SubscriptionState> emit,
  ) async {
    try {
      final response = await _repository.getPaymentStatus(event.chargeId);
      if (response.success && response.data != null) {
        emit(PaymentStatusUpdated(paymentStatus: response.data!));

        if (response.data!.isCompleted) {
          _pollingTimer?.cancel();
          await _onLoadCurrentSubscription(
            const LoadCurrentSubscription(),
            emit,
          );
        } else if (response.data!.isFailed || response.data!.isExpired) {
          _pollingTimer?.cancel();
        }
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to check payment status',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }

  void _onStartPaymentPolling(
    StartPaymentPolling event,
    Emitter<SubscriptionState> emit,
  ) {
    _pollingTimer?.cancel();
    emit(PaymentPollingStarted(chargeId: event.chargeId));

    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      add(CheckPaymentStatus(chargeId: event.chargeId));
    });

    add(CheckPaymentStatus(chargeId: event.chargeId));
  }

  void _onStopPaymentPolling(
    StopPaymentPolling event,
    Emitter<SubscriptionState> emit,
  ) {
    _pollingTimer?.cancel();
    emit(const PaymentPollingStopped());
  }

  Future<void> _onLoadPaymentHistory(
    LoadPaymentHistory event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(SubscriptionLoading());
    try {
      final response = await _repository.getPaymentHistory(limit: event.limit);
      if (response.success && response.data != null) {
        emit(PaymentHistoryLoaded(payments: response.data!));
      } else {
        emit(SubscriptionError(
          message: response.message ?? 'Failed to load payment history',
        ));
      }
    } catch (e) {
      emit(SubscriptionError(message: e.toString()));
    }
  }
}
