enum ErrorCode {
  userAlreadyExists('USER_ALREADY_EXISTS'),
  invalidEmailOrPassword('INVALID_EMAIL_OR_PASSWORD'),
  accountDeactivated('ACCOUNT_DEACTIVATED'),
  userNotFound('USER_NOT_FOUND'),
  invalidRefreshToken('INVALID_REFRESH_TOKEN'),
  emailAlreadyVerified('EMAIL_ALREADY_VERIFIED'),
  invalidVerificationToken('INVALID_VERIFICATION_TOKEN'),
  verificationTokenExpired('VERIFICATION_TOKEN_EXPIRED'),
  invalidTokenType('INVALID_TOKEN_TYPE'),
  failedToSendVerificationEmail('FAILED_TO_SEND_VERIFICATION_EMAIL'),
  failedToSendPasswordResetEmail('FAILED_TO_SEND_PASSWORD_RESET_EMAIL'),
  googleClientIdNotConfigured('GOOGLE_CLIENT_ID_NOT_CONFIGURED'),
  googleTokenAudienceMismatch('GOOGLE_TOKEN_AUDIENCE_MISMATCH'),
  googleTokenExpired('GOOGLE_TOKEN_EXPIRED'),
  invalidGoogleToken('INVALID_GOOGLE_TOKEN'),
  googleTokenVerificationFailed('GOOGLE_TOKEN_VERIFICATION_FAILED'),
  googleTokenNoPayload('GOOGLE_TOKEN_NO_PAYLOAD'),
  googleEmailNotProvided('GOOGLE_EMAIL_NOT_PROVIDED'),
  invalidOtp('INVALID_OTP'),
  otpExpired('OTP_EXPIRED'),
  otpMismatch('OTP_MISMATCH'),
  otpRateLimited('OTP_RATE_LIMITED'),
  newDeviceLogin('NEW_DEVICE_LOGIN'),
  sessionNotFound('SESSION_NOT_FOUND'),
  maxSessionsReached('MAX_SESSIONS_REACHED'),
  deviceNotRecognized('DEVICE_NOT_RECOGNIZED'),
  accountLocked('ACCOUNT_LOCKED'),
  tickerNotFound('TICKER_NOT_FOUND'),
  alarmNotFound('ALARM_NOT_FOUND'),
  maxRetriesExceeded('MAX_RETRIES_EXCEEDED'),
  failedToLoadMarkets('FAILED_TO_LOAD_MARKETS'),
  unsupportedExchange('UNSUPPORTED_EXCHANGE'),
  maxWatchlistsReached('MAX_WATCHLISTS_REACHED'),
  watchlistNotFound('WATCHLIST_NOT_FOUND'),
  watchlistCannotBeDeleted('WATCHLIST_CANNOT_BE_DELETED'),
  maxTickersReached('MAX_TICKERS_REACHED'),
  tickerAlreadyInWatchlist('TICKER_ALREADY_IN_WATCHLIST'),
  watchlistItemNotFound('WATCHLIST_ITEM_NOT_FOUND'),
  indicatorNotFound('INDICATOR_NOT_FOUND'),
  indicatorAccessDenied('INDICATOR_ACCESS_DENIED'),
  invalidIndicatorData('INVALID_INDICATOR_DATA'),
  maxIndicatorsPerUserReached('MAX_INDICATORS_PER_USER_REACHED'),
  invalidIndicatorType('INVALID_INDICATOR_TYPE'),
  settingsTooLarge('SETTINGS_TOO_LARGE'),
  settingsTooDeep('SETTINGS_TOO_DEEP'),
  invalidIndicatorPanelId('INVALID_INDICATOR_PANEL_ID'),
  environmentVariableRequired('ENVIRONMENT_VARIABLE_REQUIRED'),
  internalServerError('INTERNAL_SERVER_ERROR'),
  unauthorized('UNAUTHORIZED'),
  validationError('VALIDATION_ERROR');

  final String value;
  const ErrorCode(this.value);

  static ErrorCode? fromString(String? code) {
    if (code == null) return null;
    try {
      return ErrorCode.values.firstWhere(
        (e) => e.value == code,
        orElse: () => throw ArgumentError('Unknown error code: $code'),
      );
    } catch (e) {
      return null;
    }
  }
}
