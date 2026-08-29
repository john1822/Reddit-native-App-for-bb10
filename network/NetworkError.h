#ifndef NETWORKERROR_H
#define NETWORKERROR_H

#include <QString>

namespace Reddit {

class NetworkError
{
public:
    NetworkError();
    NetworkError(const QString &message);
    virtual ~NetworkError();

    QString message() const { return m_message; }

    static NetworkError timeout();
    static NetworkError connectionFailed();
    static NetworkError sslError();
    static NetworkError invalidResponse();
    static NetworkError unknown();

private:
    QString m_message;
};

} // namespace Reddit

#endif // NETWORKERROR_H