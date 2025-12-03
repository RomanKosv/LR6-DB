use test_kino;

CREATE TABLE Halls (
    HallID INT PRIMARY KEY AUTO_INCREMENT,
    HallName VARCHAR(100),
    HallAddress VARCHAR(100)
);

CREATE TABLE Films (
    FilmID INT PRIMARY KEY AUTO_INCREMENT,
    FilmTitle VARCHAR(100),
    DistributionLicenseNumber VARCHAR(100),
    AgeRestriction VARCHAR(20),
    FilmFormat VARCHAR(100),
    FilmDescription TEXT
);

CREATE TABLE SeatCategories (
    SeatCategoryID INT PRIMARY KEY AUTO_INCREMENT,
    SeatCategoryName VARCHAR(100),
    SeatCategoryDescription TEXT
);

CREATE TABLE Discounts (
    DiscountID INT PRIMARY KEY AUTO_INCREMENT,
    DiscountName VARCHAR(100),
    DiscountPercent DECIMAL(5,2),
    DiscountConditions TEXT
);

CREATE TABLE Screenings (
    ScreeningDateTime DATETIME,
    HallID INT,
    FilmID INT,
    BaseSeatPrice DECIMAL(10,2),
    PRIMARY KEY (ScreeningDateTime, HallID),
    FOREIGN KEY (HallID) REFERENCES Halls(HallID),
    FOREIGN KEY (FilmID) REFERENCES Films(FilmID)
);

CREATE TABLE Seats (
    HallID INT,
    RowNumber INT,
    SeatNumber INT,
    SeatCategoryID INT,
    PRIMARY KEY (HallID, RowNumber, SeatNumber),
    FOREIGN KEY (HallID) REFERENCES Halls(HallID) ON DELETE CASCADE,
    FOREIGN KEY (SeatCategoryID) REFERENCES SeatCategories(SeatCategoryID)
);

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

CREATE TABLE TicketDiscounts (
    TicketNumber VARCHAR(50),
    TicketSeries VARCHAR(50),
    DiscountID INT,
    PRIMARY KEY (TicketNumber, TicketSeries, DiscountID),
    FOREIGN KEY (TicketNumber, TicketSeries) REFERENCES Tickets(TicketNumber, TicketSeries) ON DELETE CASCADE,
    FOREIGN KEY (DiscountID) REFERENCES Discounts(DiscountID)
);
