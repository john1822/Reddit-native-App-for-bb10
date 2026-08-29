#include "NetworkError.h"

using namespace Reddit;

NetworkError::NetworkError()
    : m_message("unknown error")
{
}

NetworkError::NetworkError(const QString &message)
    : m_message(message)
{
}

NetworkError::~NetworkError()
{
}

NetworkError NetworkError::timeout()
{
    return NetworkError("Network timeout");
}

NetworkError NetworkError::connectionFailed()
{
    return NetworkError("Connection failed");
}

NetworkError NetworkError::sslError()
{
    return NetworkError("SSL/TLS error");
}

NetworkError NetworkError::invalidResponse()
{
    return NetworkError("Invalid server response");
}

NetworkError NetworkError::unknown()
{
    return NetworkError("Unknown network error");
}