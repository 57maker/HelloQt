#pragma once

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

class Backend : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString statusText READ statusText NOTIFY statusTextChanged)

public:
    explicit Backend(QObject *parent = nullptr)
        : QObject(parent), m_statusText("等待點擊測試...") {}

    QString statusText() const { return m_statusText; }

    // 供 QML 按鈕直接呼叫的 C++ 方法
    Q_INVOKABLE void onButtonClicked() {
        m_clickCount++;
        m_statusText = QString("C++ 收到觸控事件！累計點擊：%1 次").arg(m_clickCount);
        emit statusTextChanged();
    }

signals:
    void statusTextChanged();

private:
    QString m_statusText;
    int m_clickCount = 0;
};