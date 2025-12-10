#include "databasemanager.h"

#include <QSqlError>
#include <QSqlQuery>
#include <QDebug>
#include <qdatetime>

DatabaseManager::DatabaseManager(QObject *parent)
    : QObject(parent)
{
}

bool DatabaseManager::initDatabase(const QString &dbPath)
{
    db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName(dbPath);

    if (!db.open()) {
        qWarning() << "Error opening database:" << db.lastError().text();
        return false;
    }
    QSqlQuery q(db);
    q.exec("PRAGMA foreign_keys = ON");

    qDebug() << "Database connected successfully!";
    return true;
}

QSqlQueryModel* DatabaseManager::createQueryModel(const QString &query)
{
    QSqlQueryModel *model = new QSqlQueryModel();
    model->setQuery(query, db);

    if (model->lastError().isValid()) {
        qWarning() << "Query error:" << model->lastError().text();
    }

    return model;
}

QSqlQueryModel* DatabaseManager::getFilmsModel()
{
    return createQueryModel("SELECT FilmID, FilmTitle, AgeRestriction, FilmFormat FROM Films");
}

QSqlQueryModel* DatabaseManager::getScreeningsModel()
{
    return createQueryModel("SELECT ScreeningDateTime, HallID, FilmID, BaseSeatPrice FROM Screenings");
}

QSqlQueryModel* DatabaseManager::getDiscountsModel()
{
    return createQueryModel("SELECT DiscountID, DiscountName, DiscountPercent FROM Discounts");
}

QSqlQueryModel* DatabaseManager::getHallsModel()
{
    return createQueryModel("SELECT HallID, HallName, HallAddress FROM Halls");
}

QSqlQueryModel *DatabaseManager::getTicketsModel()
{
    return createQueryModel("SELECT * from Tickets");
}
bool DatabaseManager::tryReserveTicket(const QString& ticketNum, const QString& series,
                      const QString& fiscalDoc, const QDateTime& screeningDT,
                      int hallID, int row, int seat, bool pushkinCard) {

    QSqlQuery q(db);

    // 1. Проверяем уникальность билета
    q.prepare("SELECT 1 FROM Tickets WHERE TicketNumber = ? AND TicketSeries = ?");
    q.addBindValue(ticketNum);
    q.addBindValue(series);
    if (q.exec() && q.next()) {
        qWarning() << "ticket alredy exist";
        return false;  // билет уже есть
    }

    // 2. Проверяем доступность места
    q.prepare("SELECT Reserved FROM seats_reserve WHERE ScreeningDateTime = ? AND HallID = ? AND RowNumber = ? AND SeatNumber = ?");
    q.addBindValue(screeningDT.toString("yyyy-MM-dd hh:mm:ss"));
    q.addBindValue(hallID);
    q.addBindValue(row);
    q.addBindValue(seat);
    if (q.exec() && (!q.next() || q.value(0).toInt() == 1)) {
        qWarning() << "seat reserved";
        return false;  // место занято
    }

    // 3. Создаём билет
    q.prepare("INSERT INTO Tickets (TicketNumber, TicketSeries, FiscalDocumentNumber, ScreeningDateTime, HallID, RowNumber, SeatNumber, PurchasedWithPushkinCard, WasRefunded) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0)");
    q.addBindValue(ticketNum);
    q.addBindValue(series);
    q.addBindValue(fiscalDoc);
    q.addBindValue(screeningDT.toString("yyyy-MM-dd hh:mm:ss"));
    q.addBindValue(hallID);
    q.addBindValue(row);
    q.addBindValue(seat);
    q.addBindValue(pushkinCard);
    bool ok = q.exec();
    if(!ok) qWarning() << q.lastError().text();
    return ok;
}

bool DatabaseManager::tryReserveTicket_str(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QString &screeningDT_, QString hallID_, QString row_, QString seat_, QString pushkinCard_)
{
    auto screeningDt = QDateTime::fromString(screeningDT_, Qt::ISODate);
    if (!screeningDt.isValid()) {
        qWarning() << "fail date";
        return false;
    }
    bool ok;
    auto hallID = hallID_.toInt(&ok);
    if (!ok) {
        qWarning() << "fail hall"<<hallID;
        return false;
    }
    auto row = row_.toInt(&ok);
    if (!ok) {
        qWarning() << "fail row"<<row;
        return false;
    }
    auto seat = seat_.toInt(&ok);
    if (!ok) {
        qWarning() << "fail seat" << seat;
        return false;
    }
    if (pushkinCard_ != "yes" && pushkinCard_ != "no") return false;
    qWarning() << "pushkin passed";
    auto pushkin = pushkinCard_ == "yes";
    return tryReserveTicket(ticketNum, series, fiscalDoc, screeningDt, hallID, row, seat, pushkin);
}

bool DatabaseManager::tryRefundTicket(const QString &ticketNum, const QString &series)
{
    QSqlQuery q(db);
    q.prepare("update tickets set WasRefunded = 1 where TicketNumber = ? and TicketSeries = ? and WasRefunded = 0");
    q.addBindValue(ticketNum);
    q.addBindValue(series);
    if (q.exec() && q.numRowsAffected() > 0) return true;
    else return false;
}

bool DatabaseManager::tryRemoveTicket(const QString &ticketNum, const QString &series)
{
    QSqlQuery q(db);
    qDebug() << ticketNum << "   " <<series << "to del";
    q.prepare("delete from Tickets where TicketNumber = ? and TicketSeries = ?");
    q.addBindValue(ticketNum);
    q.addBindValue(series);
    if (q.exec()) {
        if(q.numRowsAffected() > 0) return true;
        else return false;
    }
    else {
        qWarning() << q.lastError().text();
        return false;
    }
}

bool DatabaseManager::tryUpdateTicket(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QDateTime &screeningDT, int hallID, int row, int seat, bool pushkinCard)
{
    return tryRemoveTicket(ticketNum, series) && tryReserveTicket(ticketNum, series, fiscalDoc, screeningDT, hallID, row, seat, pushkinCard);
}

bool DatabaseManager::tryUpdateTicket_str(const QString &ticketNum, const QString &series, const QString &fiscalDoc, const QString &screeningDT_, QString hallID_, QString row_, QString seat_, QString pushkinCard_)
{
    auto screeningDt = QDateTime::fromString(screeningDT_, Qt::ISODate);
    if (!screeningDt.isValid()) {
        qWarning() << "fail date";
        return false;
    }
    bool ok;
    auto hallID = hallID_.toInt(&ok);
    if (!ok) {
        qWarning() << "fail hall"<<hallID;
        return false;
    }
    auto row = row_.toInt(&ok);
    if (!ok) {
        qWarning() << "fail row"<<row;
        return false;
    }
    auto seat = seat_.toInt(&ok);
    if (!ok) {
        qWarning() << "fail seat" << seat;
        return false;
    }
    if (pushkinCard_ != "yes" && pushkinCard_ != "no") return false;
    qWarning() << "pushkin passed";
    auto pushkin = pushkinCard_ == "yes";
    return tryUpdateTicket(ticketNum, series, fiscalDoc, screeningDt, hallID, row, seat, pushkin);
}

void DatabaseManager::updateModel(QSqlQueryModel *model)
{
    model->setQuery(model->query().lastQuery(), db);
}
