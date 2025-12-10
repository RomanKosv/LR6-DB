#include "databasemanager.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QDebug>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QQmlContext>

int main(int argc, char *argv[])
{

    QGuiApplication app(argc, argv);

    DatabaseManager db;
    if (!db.initDatabase("C:/Users/Public/LR_DB_R/cinema.db")) {
        qWarning() << "Failed to initialize database";
        return -1;
    }

    QQmlApplicationEngine engine;

    engine.rootContext()->setContextProperty("dbManager", &db);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("LR_DB_R", "Main");

    return app.exec();
}
