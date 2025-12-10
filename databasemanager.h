#ifndef DATABASEMANAGER_H
#define DATABASEMANAGER_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlQueryModel>
#include <QString>

class DatabaseManager : public QObject
{
    Q_OBJECT

public:
    explicit DatabaseManager(QObject *parent = nullptr);

    Q_INVOKABLE bool initDatabase(const QString &dbPath);
    Q_INVOKABLE QSqlQueryModel* getFilmsModel();
    Q_INVOKABLE QSqlQueryModel* getScreeningsModel();
    Q_INVOKABLE QSqlQueryModel* getDiscountsModel();
    Q_INVOKABLE QSqlQueryModel* getHallsModel();
    Q_INVOKABLE QSqlQueryModel* getTicketsModel();
    Q_INVOKABLE bool tryReserveTicket(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QDateTime &screeningDT, int hallID, int row, int seat, bool pushkinCard);
    Q_INVOKABLE bool tryReserveTicket_str(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QString &screeningDT, QString hallID, QString row, QString seat, QString pushkinCard);
    Q_INVOKABLE bool tryRefundTicket(const QString &ticketNum, const QString &series);
    Q_INVOKABLE bool tryRemoveTicket(const QString &ticketNum, const QString &series);
    Q_INVOKABLE bool tryUpdateTicket(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QDateTime &screeningDT, int hallID, int row, int seat, bool pushkinCard);
    Q_INVOKABLE bool tryUpdateTicket_str(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QString &screeningDT, QString hallID, QString row, QString seat, QString pushkinCard);
    Q_INVOKABLE void updateModel(QSqlQueryModel* model);
private:
    QSqlDatabase db;

    QSqlQueryModel* createQueryModel(const QString &query);
};

#endif // DATABASEMANAGER_H
