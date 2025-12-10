-- ============================================================================
-- Код базы данных для кинотеатра (SQLite версия)
-- Перевод с MySQL на SQLite
-- ============================================================================

-- ============================================================================
-- 1. ТАБЛИЦА Halls (Залы)
-- ============================================================================
CREATE TABLE Halls (
    HallID INTEGER PRIMARY KEY AUTOINCREMENT,
    HallName VARCHAR(100),
    HallAddress VARCHAR(100)
);

-- ============================================================================
-- 2. ТАБЛИЦА Films (Фильмы)
-- ============================================================================
CREATE TABLE Films (
    FilmID INTEGER PRIMARY KEY AUTOINCREMENT,
    FilmTitle VARCHAR(100),
    DistributionLicenseNumber VARCHAR(100),
    AgeRestriction VARCHAR(20),
    FilmFormat VARCHAR(100),
    FilmDescription TEXT
);

-- ============================================================================
-- 3. ТАБЛИЦА SeatCategories (Категории мест)
-- ============================================================================
CREATE TABLE SeatCategories (
    SeatCategoryID INTEGER PRIMARY KEY AUTOINCREMENT,
    SeatCategoryName VARCHAR(100),
    SeatCategoryDescription TEXT
);

-- ============================================================================
-- 4. ТАБЛИЦА Discounts (Скидки)
-- ============================================================================
CREATE TABLE Discounts (
    DiscountID INTEGER PRIMARY KEY AUTOINCREMENT,
    DiscountName VARCHAR(100),
    DiscountPercent DECIMAL(5,2),
    DiscountConditions TEXT
);

-- ============================================================================
-- 5. ТАБЛИЦА Screenings (Сеансы)
-- ============================================================================
CREATE TABLE Screenings (
    ScreeningDateTime DATETIME,
    HallID INT,
    FilmID INT,
    BaseSeatPrice DECIMAL(10,2),
    PRIMARY KEY (ScreeningDateTime, HallID),
    FOREIGN KEY (HallID) REFERENCES Halls(HallID),
    FOREIGN KEY (FilmID) REFERENCES Films(FilmID)
);

-- ============================================================================
-- 6. ТАБЛИЦА Seats (Места)
-- ============================================================================
CREATE TABLE Seats (
    HallID INT,
    RowNumber INT,
    SeatNumber INT,
    SeatCategoryID INT,
    PRIMARY KEY (HallID, RowNumber, SeatNumber),
    FOREIGN KEY (HallID) REFERENCES Halls(HallID) ON DELETE CASCADE,
    FOREIGN KEY (SeatCategoryID) REFERENCES SeatCategories(SeatCategoryID)
);

-- ============================================================================
-- 7. ТАБЛИЦА Tickets (Билеты)
-- ============================================================================
CREATE TABLE Tickets (
    TicketNumber VARCHAR(20),
    TicketSeries VARCHAR(20),
    FiscalDocumentNumber VARCHAR(20),
    ScreeningDateTime DATETIME,
    HallID INT,
    RowNumber INT,
    SeatNumber INT,
    PurchasedWithPushkinCard BOOLEAN,
    WasRefunded BOOLEAN,
    PRIMARY KEY (TicketNumber, TicketSeries),
    FOREIGN KEY (ScreeningDateTime, HallID) REFERENCES Screenings(ScreeningDateTime, HallID),
    FOREIGN KEY (HallID, RowNumber, SeatNumber) REFERENCES Seats(HallID, RowNumber, SeatNumber)
);

-- ============================================================================
-- 8. ТАБЛИЦА TicketDiscounts (Скидки на билеты)
-- ============================================================================
CREATE TABLE TicketDiscounts (
    TicketNumber VARCHAR(50),
    TicketSeries VARCHAR(50),
    DiscountID INT,
    PRIMARY KEY (TicketNumber, TicketSeries, DiscountID),
    FOREIGN KEY (TicketNumber, TicketSeries) REFERENCES Tickets(TicketNumber, TicketSeries) ON DELETE CASCADE,
    FOREIGN KEY (DiscountID) REFERENCES Discounts(DiscountID)
);

-- ============================================================================
-- 9. ПРЕДСТАВЛЕНИЕ seats_reserve (Статус зарезервированных мест)
-- ============================================================================
CREATE VIEW seats_reserve AS
SELECT
    scr.ScreeningDateTime,
    scr.HallID,
    Seats.RowNumber,
    Seats.SeatNumber,
    CASE
        WHEN count(Tickets.TicketNumber) = 0 THEN 0
        WHEN SUM(CASE WHEN Tickets.WasRefunded = 0 THEN 1 ELSE 0 END) > 0 THEN 1
        ELSE 0
    END AS Reserved
FROM Screenings scr
JOIN Seats ON Seats.HallID = scr.HallID
LEFT JOIN Tickets ON
    Tickets.HallID = scr.HallID
    AND Tickets.ScreeningDateTime = scr.ScreeningDateTime
    AND Tickets.RowNumber = Seats.RowNumber
    AND Tickets.SeatNumber = Seats.SeatNumber
GROUP BY scr.ScreeningDateTime, scr.HallID, Seats.RowNumber, Seats.SeatNumber;

-- ============================================================================
-- ЗАПОЛНЕНИЕ ДАННЫХ
-- ============================================================================

-- ============================================================================
-- 1. ТАБЛИЦА Halls (Залы)
-- ============================================================================
INSERT INTO Halls (HallName, HallAddress) VALUES
('Зал №1 Премиум', 'г. Москва, ул. Тверская, д. 12'),
('Зал №2 Стандарт', 'г. Москва, ул. Тверская, д. 12'),
('Зал №3 IMAX', 'г. Москва, пр-т Мира, д. 45'),
('Зал №4 VIP', 'г. Санкт-Петербург, Невский пр-т, д. 78'),
('Зал №5 Комфорт', 'г. Санкт-Петербург, Невский пр-т, д. 78');

-- ============================================================================
-- 2. ТАБЛИЦА Films (Фильмы)
-- ============================================================================
INSERT INTO Films (FilmTitle, DistributionLicenseNumber, AgeRestriction, FilmFormat, FilmDescription) VALUES
('Оппенгеймер', 'УП-2023-123456', '16+', 'IMAX', 'Биографическая драма Кристофера Нолана о физике-теоретике Роберте Оппенгеймере и создании атомной бомбы'),
('Барби', 'УП-2023-987654', '12+', '2D', 'Комедийная фантазия о кукле Барби, отправившейся в реальный мир для поиска смысла жизни'),
('Дюна: Часть вторая', 'УП-2024-456789', '12+', 'IMAX 3D', 'Продолжение эпической научно-фантастической саги по роману Фрэнка Герберта'),
('Бедные-бедные твари', 'УП-2024-789123', '18+', '2D', 'Фантастическая драма о женщине, воскрешенной гениальным ученым'),
('Наполеон', 'УП-2023-321654', '16+', '2D', 'Историческая эпопея Ридли Скотта о взлете и падении французского императора');

-- ============================================================================
-- 3. ТАБЛИЦА SeatCategories (Категории мест)
-- ============================================================================
INSERT INTO SeatCategories (SeatCategoryName, SeatCategoryDescription) VALUES
('Стандарт', 'Обычные места для всех категорий зрителей с комфортными креслами'),
('Для инвалидов', 'Специально оборудованные места с расширенным проходом и креплениями для инвалидных колясок'),
('Для слабовидящих', 'Места в первых рядах, оснащенные системой аудиоописания и тифлокомментирования'),
('VIP', 'Премиальные места с увеличенным пространством, кожаными креслами-реклайнерами'),
('Ложа', 'Эксклюзивные места на балконе с отдельным входом и обслуживанием');

-- ============================================================================
-- 4. ТАБЛИЦА Discounts (Скидки)
-- ============================================================================
INSERT INTO Discounts (DiscountName, DiscountPercent, DiscountConditions) VALUES
('Студенческая', 15.00, 'Для студентов очной формы обучения при предъявлении действующего студенческого билета'),
('Пенсионная', 20.00, 'Для граждан пенсионного возраста при предъявлении пенсионного удостоверения или паспорта'),
('Детская', 25.00, 'Для детей в возрасте от 3 до 12 лет включительно'),
('Утренний сеанс', 30.00, 'Действует на все сеансы, начинающиеся до 12:00 в будние дни');

-- ============================================================================
-- 5. ТАБЛИЦА Screenings (Сеансы)
-- ============================================================================
INSERT INTO Screenings (ScreeningDateTime, HallID, FilmID, BaseSeatPrice) VALUES
('2025-12-05 10:00:00', 1, 1, 500.00),
('2025-12-05 14:30:00', 2, 2, 400.00),
('2025-12-05 18:00:00', 3, 3, 800.00),
('2025-12-06 12:00:00', 4, 4, 600.00),
('2025-12-06 20:00:00', 5, 5, 450.00);

-- ============================================================================
-- 6. ТАБЛИЦА Seats (Места)
-- ============================================================================
INSERT INTO Seats (HallID, RowNumber, SeatNumber, SeatCategoryID) VALUES
(1, 1, 5, 3),
(1, 5, 10, 1),
(2, 3, 8, 2),
(3, 7, 15, 4),
(4, 10, 20, 5);

-- ============================================================================
-- 7. ТАБЛИЦА Tickets (Билеты)
-- ============================================================================
INSERT INTO Tickets (TicketNumber, TicketSeries, FiscalDocumentNumber, ScreeningDateTime, HallID, RowNumber, SeatNumber, PurchasedWithPushkinCard, WasRefunded) VALUES
('0001234567', 'АБ', 'ФД-2025120501234', '2025-12-05 10:00:00', 1, 1, 5, 0, 0),
('0001234568', 'АБ', 'ФД-2025120501235', '2025-12-05 10:00:00', 1, 5, 10, 1, 0),
('0001234569', 'ВГ', 'ФД-2025120501236', '2025-12-05 14:30:00', 2, 3, 8, 0, 0),
('0001234570', 'ВГ', 'ФД-2025120501237', '2025-12-05 18:00:00', 3, 7, 15, 0, 1),
('0001234571', 'ДЕ', 'ФД-2025120601238', '2025-12-06 12:00:00', 4, 10, 20, 0, 0);

-- ============================================================================
-- 8. ТАБЛИЦА TicketDiscounts (Скидки на билеты)
-- ============================================================================
INSERT INTO TicketDiscounts (TicketNumber, TicketSeries, DiscountID) VALUES
('0001234567', 'АБ', 1),
('0001234569', 'ВГ', 3),
('0001234570', 'ВГ', 4),
('0001234571', 'ДЕ', 2);

-- ============================================================================
-- КОНЕЦ СКРИПТА
-- ============================================================================
