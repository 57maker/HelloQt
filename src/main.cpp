#include <QDebug>
#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // 載入內嵌的 Noto Sans TC 字型並設為全域預設字型
    const int fontId = QFontDatabase::addApplicationFont(
        QStringLiteral(":/assets/fonts/NotoSansTC-VariableFont_wght.ttf"));
    if (fontId != -1) {
        const QStringList families = QFontDatabase::applicationFontFamilies(fontId);
        if (!families.isEmpty()) {
            app.setFont(QFont(families.first()));
        }
    } else {
        qWarning() << "Failed to load font: :/assets/fonts/NotoSansTC-VariableFont_wght.ttf";
    }

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule(QML_MODULE_URI, "Main");

    return app.exec();
}