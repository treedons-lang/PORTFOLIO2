/*
  Cinema Ticket Booking System
  Microsoft SQL Server / T-SQL

  Creates a sample database and loads realistic Thai-language demo data.
*/

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_ID(N'CinemaBookingDB') IS NULL
BEGIN
    CREATE DATABASE CinemaBookingDB;
END;
GO

USE CinemaBookingDB;
GO

IF OBJECT_ID(N'dbo.PaymentItems', N'U') IS NOT NULL DROP TABLE dbo.PaymentItems;
IF OBJECT_ID(N'dbo.Payments', N'U') IS NOT NULL DROP TABLE dbo.Payments;
IF OBJECT_ID(N'dbo.BookingSeats', N'U') IS NOT NULL DROP TABLE dbo.BookingSeats;
IF OBJECT_ID(N'dbo.Bookings', N'U') IS NOT NULL DROP TABLE dbo.Bookings;
IF OBJECT_ID(N'dbo.CartItems', N'U') IS NOT NULL DROP TABLE dbo.CartItems;
IF OBJECT_ID(N'dbo.CookieConsents', N'U') IS NOT NULL DROP TABLE dbo.CookieConsents;
IF OBJECT_ID(N'dbo.UserFavorites', N'U') IS NOT NULL DROP TABLE dbo.UserFavorites;
IF OBJECT_ID(N'dbo.Promotions', N'U') IS NOT NULL DROP TABLE dbo.Promotions;
IF OBJECT_ID(N'dbo.Showtimes', N'U') IS NOT NULL DROP TABLE dbo.Showtimes;
IF OBJECT_ID(N'dbo.Seats', N'U') IS NOT NULL DROP TABLE dbo.Seats;
IF OBJECT_ID(N'dbo.Movies', N'U') IS NOT NULL DROP TABLE dbo.Movies;
IF OBJECT_ID(N'dbo.Theaters', N'U') IS NOT NULL DROP TABLE dbo.Theaters;
IF OBJECT_ID(N'dbo.Users', N'U') IS NOT NULL DROP TABLE dbo.Users;
IF OBJECT_ID(N'dbo.Branches', N'U') IS NOT NULL DROP TABLE dbo.Branches;
GO

CREATE TABLE dbo.Branches
(
    BranchID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Branches PRIMARY KEY,
    BranchName NVARCHAR(150) NOT NULL,
    Province NVARCHAR(100) NOT NULL,
    Zone NVARCHAR(100) NOT NULL,
    Address NVARCHAR(500) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Branches_IsActive DEFAULT (1),
    CONSTRAINT UQ_Branches_BranchName UNIQUE (BranchName),
    CONSTRAINT CK_Branches_Phone CHECK (LEN(LTRIM(RTRIM(Phone))) >= 9)
);
GO

CREATE TABLE dbo.Theaters
(
    TheaterID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Theaters PRIMARY KEY,
    BranchID INT NOT NULL,
    TheaterName NVARCHAR(100) NOT NULL,
    ScreenSystem NVARCHAR(50) NOT NULL,
    TotalCapacity INT NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Theaters_IsActive DEFAULT (1),
    CONSTRAINT FK_Theaters_Branches FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches (BranchID),
    CONSTRAINT UQ_Theaters_Branch_Theater UNIQUE (BranchID, TheaterName),
    CONSTRAINT CK_Theaters_ScreenSystem
        CHECK (ScreenSystem IN (N'Digital 2D', N'Digital 3D', N'IMAX', N'4DX')),
    CONSTRAINT CK_Theaters_TotalCapacity CHECK (TotalCapacity > 0)
);
GO

CREATE TABLE dbo.Movies
(
    MovieID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Movies PRIMARY KEY,
    ThaiTitle NVARCHAR(200) NOT NULL,
    EnglishTitle NVARCHAR(200) NULL,
    Synopsis NVARCHAR(MAX) NULL,
    Category NVARCHAR(100) NOT NULL,
    DurationMinutes INT NOT NULL,
    Rating NVARCHAR(20) NOT NULL,
    PosterUrl NVARCHAR(500) NULL,
    TrailerUrl NVARCHAR(500) NULL,
    ReleaseDate DATE NOT NULL,
    MovieStatus NVARCHAR(20) NOT NULL CONSTRAINT DF_Movies_Status DEFAULT (N'ComingSoon'),
    CONSTRAINT CK_Movies_Duration CHECK (DurationMinutes > 0),
    CONSTRAINT CK_Movies_Status CHECK (MovieStatus IN (N'NowShowing', N'ComingSoon'))
);
GO

CREATE TABLE dbo.Seats
(
    SeatID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Seats PRIMARY KEY,
    TheaterID INT NOT NULL,
    SeatRow CHAR(2) NOT NULL,
    SeatNumber INT NOT NULL,
    SeatType NVARCHAR(20) NOT NULL,
    Surcharge DECIMAL(10,2) NOT NULL CONSTRAINT DF_Seats_Surcharge DEFAULT (0),
    CONSTRAINT FK_Seats_Theaters FOREIGN KEY (TheaterID)
        REFERENCES dbo.Theaters (TheaterID),
    CONSTRAINT UQ_Seats_Theater_Row_Number UNIQUE (TheaterID, SeatRow, SeatNumber),
    CONSTRAINT CK_Seats_SeatRow CHECK (LEN(LTRIM(RTRIM(SeatRow))) > 0),
    CONSTRAINT CK_Seats_SeatNumber CHECK (SeatNumber > 0),
    CONSTRAINT CK_Seats_SeatType CHECK (SeatType IN (N'Normal', N'Honeymoon', N'VIP')),
    CONSTRAINT CK_Seats_Surcharge CHECK (Surcharge >= 0)
);
GO

CREATE TABLE dbo.Showtimes
(
    ShowtimeID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Showtimes PRIMARY KEY,
    MovieID INT NOT NULL,
    TheaterID INT NOT NULL,
    ShowtimeDate DATE NOT NULL,
    StartTime TIME(0) NOT NULL,
    AudioSubtitle NVARCHAR(20) NOT NULL,
    BasePrice DECIMAL(10,2) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Showtimes_IsActive DEFAULT (1),
    CONSTRAINT FK_Showtimes_Movies FOREIGN KEY (MovieID)
        REFERENCES dbo.Movies (MovieID),
    CONSTRAINT FK_Showtimes_Theaters FOREIGN KEY (TheaterID)
        REFERENCES dbo.Theaters (TheaterID),
    CONSTRAINT UQ_Showtimes_Movie_Theater_Date_Time
        UNIQUE (MovieID, TheaterID, ShowtimeDate, StartTime),
    CONSTRAINT CK_Showtimes_AudioSubtitle
        CHECK (AudioSubtitle IN (N'TH', N'EN', N'TH/EN')),
    CONSTRAINT CK_Showtimes_BasePrice CHECK (BasePrice > 0)
);
GO

CREATE TABLE dbo.Users
(
    UserID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(254) NOT NULL,
    PasswordHash NVARCHAR(512) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    PreferredBranchID INT NULL,
    Language NVARCHAR(2) NOT NULL CONSTRAINT DF_Users_Language DEFAULT (N'TH'),
    IsActive BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_Users_Branches FOREIGN KEY (PreferredBranchID)
        REFERENCES dbo.Branches (BranchID),
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT UQ_Users_Phone UNIQUE (Phone),
    CONSTRAINT CK_Users_Language CHECK (Language IN (N'TH', N'EN')),
    CONSTRAINT CK_Users_Email CHECK (Email LIKE '%_@_%._%')
);
GO

CREATE TABLE dbo.UserFavorites
(
    UserID INT NOT NULL,
    MovieID INT NOT NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_UserFavorites_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_UserFavorites PRIMARY KEY (UserID, MovieID),
    CONSTRAINT FK_UserFavorites_Users FOREIGN KEY (UserID)
        REFERENCES dbo.Users (UserID),
    CONSTRAINT FK_UserFavorites_Movies FOREIGN KEY (MovieID)
        REFERENCES dbo.Movies (MovieID)
);
GO

CREATE TABLE dbo.Promotions
(
    PromotionID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Promotions PRIMARY KEY,
    PromotionCode NVARCHAR(50) NOT NULL,
    PromotionName NVARCHAR(150) NOT NULL,
    DiscountType NVARCHAR(10) NOT NULL,
    DiscountValue DECIMAL(10,2) NOT NULL,
    MaximumDiscount DECIMAL(10,2) NULL,
    MinimumPurchase DECIMAL(10,2) NOT NULL CONSTRAINT DF_Promotions_MinimumPurchase DEFAULT (0),
    StartDate DATETIME2(0) NOT NULL,
    ExpiryDate DATETIME2(0) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Promotions_IsActive DEFAULT (1),
    CONSTRAINT UQ_Promotions_Code UNIQUE (PromotionCode),
    CONSTRAINT CK_Promotions_DiscountType CHECK (DiscountType IN (N'PERCENT', N'FIXED')),
    CONSTRAINT CK_Promotions_DiscountValue CHECK (
        DiscountValue > 0
        AND (DiscountType = N'FIXED' OR DiscountValue <= 100)
    ),
    CONSTRAINT CK_Promotions_MaximumDiscount
        CHECK (MaximumDiscount IS NULL OR MaximumDiscount >= 0),
    CONSTRAINT CK_Promotions_MinimumPurchase CHECK (MinimumPurchase >= 0),
    CONSTRAINT CK_Promotions_Period CHECK (ExpiryDate > StartDate)
);
GO

CREATE TABLE dbo.CartItems
(
    CartItemID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CartItems PRIMARY KEY,
    UserID INT NOT NULL,
    ShowtimeID INT NOT NULL,
    SeatID INT NOT NULL,
    LockedUntil DATETIME2(0) NOT NULL,
    AddedAt DATETIME2(0) NOT NULL CONSTRAINT DF_CartItems_AddedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_CartItems_Users FOREIGN KEY (UserID)
        REFERENCES dbo.Users (UserID),
    CONSTRAINT FK_CartItems_Showtimes FOREIGN KEY (ShowtimeID)
        REFERENCES dbo.Showtimes (ShowtimeID),
    CONSTRAINT FK_CartItems_Seats FOREIGN KEY (SeatID)
        REFERENCES dbo.Seats (SeatID),
    CONSTRAINT UQ_CartItems_User_Showtime_Seat UNIQUE (UserID, ShowtimeID, SeatID),
    CONSTRAINT CK_CartItems_LockedUntil CHECK (LockedUntil > AddedAt)
);
GO

CREATE TABLE dbo.Bookings
(
    BookingID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bookings PRIMARY KEY,
    UserID INT NOT NULL,
    ShowtimeID INT NOT NULL,
    PromotionID INT NULL,
    BookingReference NVARCHAR(30) NOT NULL,
    SubtotalAmount DECIMAL(10,2) NOT NULL,
    DiscountAmount DECIMAL(10,2) NOT NULL CONSTRAINT DF_Bookings_Discount DEFAULT (0),
    NetAmount AS (CONVERT(DECIMAL(10,2), SubtotalAmount - DiscountAmount)) PERSISTED,
    BookingStatus NVARCHAR(20) NOT NULL CONSTRAINT DF_Bookings_Status DEFAULT (N'Pending'),
    BookingAt DATETIME2(0) NOT NULL CONSTRAINT DF_Bookings_BookingAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_Bookings_Users FOREIGN KEY (UserID)
        REFERENCES dbo.Users (UserID),
    CONSTRAINT FK_Bookings_Showtimes FOREIGN KEY (ShowtimeID)
        REFERENCES dbo.Showtimes (ShowtimeID),
    CONSTRAINT FK_Bookings_Promotions FOREIGN KEY (PromotionID)
        REFERENCES dbo.Promotions (PromotionID),
    CONSTRAINT UQ_Bookings_Reference UNIQUE (BookingReference),
    CONSTRAINT CK_Bookings_Amounts CHECK (
        SubtotalAmount >= 0
        AND DiscountAmount >= 0
        AND DiscountAmount <= SubtotalAmount
    ),
    CONSTRAINT CK_Bookings_Status
        CHECK (BookingStatus IN (N'Pending', N'Confirmed', N'Cancelled', N'Expired'))
);
GO

CREATE TABLE dbo.BookingSeats
(
    BookingSeatID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_BookingSeats PRIMARY KEY,
    BookingID INT NOT NULL,
    ShowtimeID INT NOT NULL,
    SeatID INT NOT NULL,
    BasePrice DECIMAL(10,2) NOT NULL,
    SeatSurcharge DECIMAL(10,2) NOT NULL CONSTRAINT DF_BookingSeats_Surcharge DEFAULT (0),
    FinalSeatPrice AS (CONVERT(DECIMAL(10,2), BasePrice + SeatSurcharge)) PERSISTED,
    CONSTRAINT FK_BookingSeats_Bookings FOREIGN KEY (BookingID)
        REFERENCES dbo.Bookings (BookingID),
    CONSTRAINT FK_BookingSeats_Showtimes FOREIGN KEY (ShowtimeID)
        REFERENCES dbo.Showtimes (ShowtimeID),
    CONSTRAINT FK_BookingSeats_Seats FOREIGN KEY (SeatID)
        REFERENCES dbo.Seats (SeatID),
    CONSTRAINT UQ_BookingSeats_Showtime_Seat UNIQUE (ShowtimeID, SeatID),
    CONSTRAINT CK_BookingSeats_BasePrice CHECK (BasePrice > 0),
    CONSTRAINT CK_BookingSeats_Surcharge CHECK (SeatSurcharge >= 0)
);
GO

CREATE TABLE dbo.Payments
(
    PaymentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Payments PRIMARY KEY,
    BookingID INT NOT NULL,
    PaymentMethod NVARCHAR(20) NOT NULL,
    TransactionReference NVARCHAR(100) NULL,
    AmountPaid DECIMAL(10,2) NOT NULL,
    PaymentStatus NVARCHAR(20) NOT NULL CONSTRAINT DF_Payments_Status DEFAULT (N'Pending'),
    PaidAt DATETIME2(0) NULL,
    CONSTRAINT FK_Payments_Bookings FOREIGN KEY (BookingID)
        REFERENCES dbo.Bookings (BookingID),
    CONSTRAINT UQ_Payments_TransactionReference UNIQUE (TransactionReference),
    CONSTRAINT CK_Payments_Method
        CHECK (PaymentMethod IN (N'PromptPay', N'CreditCard', N'TrueMoney')),
    CONSTRAINT CK_Payments_Amount CHECK (AmountPaid >= 0),
    CONSTRAINT CK_Payments_Status
        CHECK (PaymentStatus IN (N'Pending', N'Paid', N'Failed', N'Refunded'))
);
GO

CREATE TABLE dbo.CookieConsents
(
    ConsentID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CookieConsents PRIMARY KEY,
    UserID INT NULL,
    SessionToken NVARCHAR(64) NULL,
    IsEssential BIT NOT NULL CONSTRAINT DF_CookieConsents_Essential DEFAULT (1),
    IsFunctional BIT NOT NULL CONSTRAINT DF_CookieConsents_Functional DEFAULT (0),
    IsAnalytics BIT NOT NULL CONSTRAINT DF_CookieConsents_Analytics DEFAULT (0),
    IsMarketing BIT NOT NULL CONSTRAINT DF_CookieConsents_Marketing DEFAULT (0),
    ConsentAt DATETIME2(0) NOT NULL CONSTRAINT DF_CookieConsents_ConsentAt DEFAULT (SYSUTCDATETIME()),
    ExpiryAt AS (CONVERT(DATETIME2(0), DATEADD(DAY, 365, ConsentAt))) PERSISTED,
    CONSTRAINT FK_CookieConsents_Users FOREIGN KEY (UserID)
        REFERENCES dbo.Users (UserID),
    CONSTRAINT CK_CookieConsents_Subject
        CHECK ((UserID IS NOT NULL AND SessionToken IS NULL)
            OR (UserID IS NULL AND SessionToken IS NOT NULL)),
    CONSTRAINT CK_CookieConsents_Essential CHECK (IsEssential = 1)
);
GO

/* Non-clustered indexes for the principal search/report workloads */
CREATE INDEX IX_Theaters_Branch_Active ON dbo.Theaters (BranchID, IsActive);
CREATE INDEX IX_Movies_Status_ReleaseDate ON dbo.Movies (MovieStatus, ReleaseDate);
CREATE INDEX IX_Seats_Theater_Type ON dbo.Seats (TheaterID, SeatType);
CREATE INDEX IX_Showtimes_Date_Movie_Theater ON dbo.Showtimes (ShowtimeDate, MovieID, TheaterID);
CREATE INDEX IX_Showtimes_Theater_Date_Time ON dbo.Showtimes (TheaterID, ShowtimeDate, StartTime);
CREATE INDEX IX_CartItems_User_Lock ON dbo.CartItems (UserID, LockedUntil);
CREATE INDEX IX_Bookings_User_Status ON dbo.Bookings (UserID, BookingStatus);
CREATE INDEX IX_Bookings_Showtime_Status ON dbo.Bookings (ShowtimeID, BookingStatus);
CREATE INDEX IX_BookingSeats_Booking ON dbo.BookingSeats (BookingID);
CREATE INDEX IX_Payments_Booking_Status ON dbo.Payments (BookingID, PaymentStatus);
CREATE INDEX IX_CookieConsents_User ON dbo.CookieConsents (UserID);
CREATE INDEX IX_CookieConsents_Session ON dbo.CookieConsents (SessionToken);
GO

/* ===== Sample data ===== */

INSERT dbo.Branches (BranchName, Province, Zone, Address, Phone, IsActive)
VALUES
(N'SF World Cinema CentralWorld', N'กรุงเทพมหานคร', N'กลางกรุงเทพ', N'99 ถนนราชดำริ เขตปทุมวัน', N'02-345-6789', 1),
(N'Major Cineplex สุขุมวิท', N'กรุงเทพมหานคร', N'กรุงเทพตะวันออก', N'1839 ถนนสุขุมวิท แขวงคลองเตย', N'02-345-6790', 1),
(N'SF Cinema Central Chiang Mai', N'เชียงใหม่', N'ภาคเหนือ', N'99/2 หมู่ 3 ถนนสุเทพ เมืองเชียงใหม่', N'053-987-654', 1);
GO

INSERT dbo.Theaters (BranchID, TheaterName, ScreenSystem, TotalCapacity, IsActive)
VALUES
(1, N'Theater 1', N'Digital 2D', 50, 1),
(1, N'Theater 2', N'IMAX', 60, 1),
(2, N'Theater 1', N'Digital 2D', 50, 1),
(2, N'Theater 3', N'4DX', 40, 1),
(3, N'Theater 1', N'Digital 2D', 50, 1);
GO

INSERT dbo.Movies
(ThaiTitle, EnglishTitle, Synopsis, Category, DurationMinutes, Rating,
 PosterUrl, TrailerUrl, ReleaseDate, MovieStatus)
VALUES
(N'ผีโพง 2', N'Ghost in the Water 2',
 N'เรื่องราวสยองขวัญของครอบครัวที่ต้องเผชิญกับความลับใต้ทะเลสาบ',
 N'สยองขวัญ', 118, N'ท 18+', N'https://example.com/posters/ghost2.jpg',
 N'https://example.com/trailers/ghost2.mp4', DATEADD(DAY, -7, CAST(GETDATE() AS DATE)), N'NowShowing'),
(N'เมืองแห่งรัก', N'City of Hearts',
 N'ความสัมพันธ์และฝันของคนรุ่นใหม่ในกรุงที่ไม่เคยหลับ',
 N'โรแมนติก', 105, N'ท 13+', N'https://example.com/posters/city-hearts.jpg',
 N'https://example.com/trailers/city-hearts.mp4', DATEADD(DAY, -3, CAST(GETDATE() AS DATE)), N'NowShowing'),
(N'ผู้พิทักษ์กาแลคซี', N'The Galaxy Guardians',
 N'กลุ่มนักผจญภัยออกเดินทางเพื่อปกป้องจักรวาล',
 N'แอ็กชัน', 132, N'ท 13+', N'https://example.com/posters/galaxy.jpg',
 N'https://example.com/trailers/galaxy.mp4', DATEADD(DAY, -1, CAST(GETDATE() AS DATE)), N'NowShowing'),
(N'ตำนานเจ้าหนูนักเวท', N'The Little Wizard',
 N'การผจญภัยของเด็กชายที่ค้นพบเวทมนตร์ในโลกของตัวเอง',
 N'แฟนตาซี', 96, N'ท ปกติ', N'https://example.com/posters/little-wizard.jpg',
 N'https://example.com/trailers/little-wizard.mp4', DATEADD(DAY, 14, CAST(GETDATE() AS DATE)), N'ComingSoon'),
(N'ความลับในบ้านข้างถนน', N'Secret House',
 N'อดีตบ้านผีสิงเผยให้เห็นความจริงที่ซ่อนมาเป็นสิบปี',
 N'ระทึกขวัญ', 110, N'ท 15+', N'https://example.com/posters/secret-house.jpg',
 N'https://example.com/trailers/secret-house.mp4', DATEADD(DAY, 21, CAST(GETDATE() AS DATE)), N'ComingSoon');
GO

/* 10 seats per row in rows A-E, plus a VIP/Honeymoon layout on some rows */
DECLARE @TheaterID INT;
DECLARE @SeatRow CHAR(1);
DECLARE @SeatNumber INT;

DECLARE theater_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT TheaterID FROM dbo.Theaters;

OPEN theater_cursor;
FETCH NEXT FROM theater_cursor INTO @TheaterID;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @SeatRow = N'A';
    WHILE @SeatRow <= N'E'
    BEGIN
        SET @SeatNumber = 1;
        WHILE @SeatNumber <= 10
        BEGIN
            INSERT dbo.Seats (TheaterID, SeatRow, SeatNumber, SeatType, Surcharge)
            VALUES (
                @TheaterID,
                @SeatRow,
                @SeatNumber,
                CASE
                    WHEN @SeatRow = N'E' THEN N'VIP'
                    WHEN @SeatRow = N'D' AND @SeatNumber IN (4,5,6,7) THEN N'Honeymoon'
                    ELSE N'Normal'
                END,
                CASE
                    WHEN @SeatRow = N'E' THEN CONVERT(DECIMAL(10,2), 100)
                    WHEN @SeatRow = N'D' AND @SeatNumber IN (4,5,6,7) THEN CONVERT(DECIMAL(10,2), 50)
                    ELSE CONVERT(DECIMAL(10,2), 0)
                END
            );
            SET @SeatNumber += 1;
        END;
        SET @SeatRow = CHAR(ASCII(@SeatRow) + 1);
    END;

    FETCH NEXT FROM theater_cursor INTO @TheaterID;
END;

CLOSE theater_cursor;
DEALLOCATE theater_cursor;
GO

INSERT dbo.Users
(FirstName, LastName, Email, PasswordHash, Phone, PreferredBranchID, Language, IsActive)
VALUES
(N'ศุภกร', N'ใจดี', N'supakorn@example.com', N'$2b$12$demoSupakornPasswordHash', N'0812345001', 1, N'TH', 1),
(N'พิมพ์ชนก', N'วัฒนะ', N'pimchanok@example.com', N'$2b$12$demoPimchanokPasswordHash', N'0823456002', 2, N'TH', 1),
(N'Michael', N'Thompson', N'michael@example.com', N'$2b$12$demoMichaelPasswordHash', N'0834567003', 3, N'EN', 1);
GO

INSERT dbo.UserFavorites (UserID, MovieID)
VALUES
(1, 1), (1, 3), (2, 2), (2, 1), (3, 3);
GO

DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();

INSERT dbo.Promotions
(PromotionCode, PromotionName, DiscountType, DiscountValue, MaximumDiscount,
 MinimumPurchase, StartDate, ExpiryDate, IsActive)
VALUES
(N'CINEMA10', N'ส่วนลดสมาชิกทั่วไป', N'PERCENT', 10.00, 200.00, 300.00,
 @Now, DATEADD(MONTH, 6, @Now), 1),
(N'FIX100', N'ลดทันที 100 บาท', N'FIXED', 100.00, NULL, 500.00,
 @Now, DATEADD(MONTH, 3, @Now), 1),
(N'WELCOME5', N'โปรโมชั่นต้อนรับสมาชิกใหม่', N'PERCENT', 5.00, 100.00, 200.00,
 @Now, DATEADD(MONTH, 1, @Now), 1);
GO

DECLARE @Today DATE = CAST(GETDATE() AS DATE);
DECLARE @Tomorrow DATE = DATEADD(DAY, 1, @Today);

INSERT dbo.Showtimes (MovieID, TheaterID, ShowtimeDate, StartTime, AudioSubtitle, BasePrice, IsActive)
VALUES
(1, 1, @Today, CONVERT(TIME(0), N'13:30'), N'TH', 220.00, 1),
(1, 2, @Today, CONVERT(TIME(0), N'18:45'), N'TH/EN', 260.00, 1),
(2, 3, @Today, CONVERT(TIME(0), N'15:20'), N'TH', 200.00, 1),
(3, 4, @Tomorrow, CONVERT(TIME(0), N'20:00'), N'TH/EN', 280.00, 1),
(4, 5, @Tomorrow, CONVERT(TIME(0), N'11:00'), N'TH', 180.00, 1),
(5, 1, @Tomorrow, CONVERT(TIME(0), N'21:30'), N'TH/EN', 220.00, 1);
GO

/* Cart demo: two active seat locks and one expired lock */
INSERT dbo.CartItems (UserID, ShowtimeID, SeatID, LockedUntil)
SELECT 1, 1, s.SeatID, DATEADD(MINUTE, 15, SYSUTCDATETIME())
FROM dbo.Seats s
WHERE s.TheaterID = 1 AND s.SeatRow = N'A' AND s.SeatNumber IN (1,2);

INSERT dbo.CartItems (UserID, ShowtimeID, SeatID, LockedUntil)
SELECT 2, 3, s.SeatID, DATEADD(MINUTE, -5, SYSUTCDATETIME())
FROM dbo.Seats s
WHERE s.TheaterID = 3 AND s.SeatRow = N'A' AND s.SeatNumber = 5;
GO

/* Confirmed demo booking */
DECLARE @BookingID INT;
DECLARE @ShowtimeID INT = (SELECT TOP (1) ShowtimeID FROM dbo.Showtimes WHERE MovieID = 1 AND TheaterID = 1);
DECLARE @PromotionID INT = (SELECT PromotionID FROM dbo.Promotions WHERE PromotionCode = N'CINEMA10');

INSERT dbo.Bookings
(UserID, ShowtimeID, PromotionID, BookingReference, SubtotalAmount, DiscountAmount, BookingStatus)
VALUES
(1, @ShowtimeID, @PromotionID, N'CB-20261211-000001', 540.00, 54.00, N'Confirmed');
SET @BookingID = SCOPE_IDENTITY();

INSERT dbo.BookingSeats (BookingID, ShowtimeID, SeatID, BasePrice, SeatSurcharge)
SELECT @BookingID, st.ShowtimeID, stSeat.SeatID,
       st.BasePrice,
       stSeat.Surcharge
FROM dbo.Showtimes st
CROSS JOIN dbo.Seats stSeat
WHERE st.ShowtimeID = @ShowtimeID
  AND stSeat.TheaterID = st.TheaterID
  AND stSeat.SeatRow = N'B'
  AND stSeat.SeatNumber IN (3,4);

INSERT dbo.Payments
(BookingID, PaymentMethod, TransactionReference, AmountPaid, PaymentStatus, PaidAt)
VALUES
(@BookingID, N'PromptPay', N'PP-20261211-000001', 486.00, N'Paid', SYSUTCDATETIME());

/* Pending demo booking */
DECLARE @PendingShowtimeID INT =
    (SELECT TOP (1) ShowtimeID FROM dbo.Showtimes WHERE MovieID = 2 AND TheaterID = 3);

INSERT dbo.Bookings
(UserID, ShowtimeID, PromotionID, BookingReference, SubtotalAmount, DiscountAmount, BookingStatus)
VALUES
(2, @PendingShowtimeID, NULL, N'CB-20261211-000002', 250.00, 0.00, N'Pending');
SET @BookingID = SCOPE_IDENTITY();

INSERT dbo.BookingSeats (BookingID, ShowtimeID, SeatID, BasePrice, SeatSurcharge)
SELECT @BookingID, st.ShowtimeID, s.SeatID, st.BasePrice, s.Surcharge
FROM dbo.Showtimes st
JOIN dbo.Seats s ON s.TheaterID = st.TheaterID
WHERE st.ShowtimeID = @PendingShowtimeID
  AND s.SeatRow = N'C'
  AND s.SeatNumber = 5;
GO

INSERT dbo.CookieConsents
(UserID, SessionToken, IsEssential, IsFunctional, IsAnalytics, IsMarketing, ConsentAt)
VALUES
(1, NULL, 1, 1, 1, 0, SYSUTCDATETIME()),
(2, NULL, 1, 1, 0, 1, SYSUTCDATETIME()),
(NULL, N'session-demo-3f8a-8b91-20261211', 1, 0, 1, 0, SYSUTCDATETIME());
GO

/* Keep seat references consistent with showtimes and booking records */
CREATE OR ALTER TRIGGER dbo.TR_CartItems_ValidateSeat
ON dbo.CartItems
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.Showtimes st ON st.ShowtimeID = i.ShowtimeID
        JOIN dbo.Seats s ON s.SeatID = i.SeatID
        WHERE s.TheaterID <> st.TheaterID
    )
    BEGIN
        THROW 50001, N'That seat does not belong to the cart item showtime theater.', 1;
    END;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_BookingSeats_ValidateSeat
ON dbo.BookingSeats
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.Bookings b ON b.BookingID = i.BookingID
        WHERE i.ShowtimeID <> b.ShowtimeID
    )
    BEGIN
        THROW 50002, N'The booking seat showtime must match the booking showtime.', 1;
    END;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.Showtimes st ON st.ShowtimeID = i.ShowtimeID
        JOIN dbo.Seats s ON s.SeatID = i.SeatID
        WHERE s.TheaterID <> st.TheaterID
    )
    BEGIN
        THROW 50003, N'That seat does not belong to the booking showtime theater.', 1;
    END;
END;
GO

/* 1) รอบฉายตามสาขาและวันที่ พร้อมจำนวนที่นั่งว่าง */
DECLARE @BranchIDSearch INT = 1;
DECLARE @ShowtimeDateSearch DATE = CAST(GETDATE() AS DATE);

SELECT
    b.BranchName,
    t.TheaterName,
    m.ThaiTitle AS MovieTitle,
    s.ShowtimeDate,
    s.StartTime,
    s.AudioSubtitle,
    s.BasePrice,
    t.TotalCapacity
      - COUNT(DISTINCT Reserved.SeatID) AS AvailableSeats
FROM dbo.Showtimes s
JOIN dbo.Movies m ON m.MovieID = s.MovieID
JOIN dbo.Theaters t ON t.TheaterID = s.TheaterID
JOIN dbo.Branches b ON b.BranchID = t.BranchID
OUTER APPLY
(
    SELECT ReservedSeat.SeatID
    FROM
    (
        SELECT bs.SeatID
        FROM dbo.BookingSeats bs
        JOIN dbo.Bookings bk ON bk.BookingID = bs.BookingID
        WHERE bs.ShowtimeID = s.ShowtimeID
          AND bk.BookingStatus IN (N'Pending', N'Confirmed')

        UNION

        SELECT ci.SeatID
        FROM dbo.CartItems ci
        WHERE ci.ShowtimeID = s.ShowtimeID
          AND ci.LockedUntil > SYSUTCDATETIME()
    ) ReservedSeat
) Reserved
WHERE t.BranchID = @BranchIDSearch
  AND s.ShowtimeDate = @ShowtimeDateSearch
  AND s.IsActive = 1
  AND t.IsActive = 1
GROUP BY
    b.BranchName, t.TheaterName, m.ThaiTitle, s.ShowtimeDate, s.StartTime,
    s.AudioSubtitle, s.BasePrice, t.TotalCapacity
ORDER BY s.StartTime;
GO

/* 2) ผังที่นั่งทั้งหมดของรอบฉาย พร้อมสถานะว่าง/ถูกจอง/อยู่ในตะกร้า และราคารวม */
DECLARE @ShowtimeIDSeatMap INT =
    (SELECT TOP (1) ShowtimeID FROM dbo.Showtimes WHERE MovieID = 1 AND TheaterID = 1);

SELECT
    st.ShowtimeID,
    s.SeatRow,
    s.SeatNumber,
    s.SeatType,
    st.BasePrice,
    s.Surcharge,
    CONVERT(DECIMAL(10,2), st.BasePrice + s.Surcharge) AS TotalSeatPrice,
    CASE
        WHEN EXISTS
        (
            SELECT 1
            FROM dbo.BookingSeats bk
            JOIN dbo.Bookings b
              ON b.BookingID = bk.BookingID
            WHERE bk.ShowtimeID = st.ShowtimeID
              AND bk.SeatID = s.SeatID
              AND b.BookingStatus IN (N'Pending', N'Confirmed')
        ) THEN N'ถูกจอง'
        WHEN EXISTS
        (
            SELECT 1
            FROM dbo.CartItems ci
            WHERE ci.ShowtimeID = st.ShowtimeID
              AND ci.SeatID = s.SeatID
              AND ci.LockedUntil > SYSUTCDATETIME()
        ) THEN N'อยู่ในตะกร้า'
        ELSE N'ว่าง'
    END AS SeatStatus
FROM dbo.Showtimes st
JOIN dbo.Seats s ON s.TheaterID = st.TheaterID
WHERE st.ShowtimeID = @ShowtimeIDSeatMap
ORDER BY s.SeatRow, s.SeatNumber;
GO

/* 3) ยอดชำระสุทธิในตะกร้าหลังหักโค้ดโปรโมชั่น */
DECLARE @CartUserID INT = 1;
DECLARE @PromotionCode NVARCHAR(50) = N'CINEMA10';

WITH CartSummary AS
(
    SELECT
        ci.UserID,
        SUM(CONVERT(DECIMAL(10,2), st.BasePrice + s.Surcharge)) AS Subtotal,
        COUNT(*) AS SeatCount
    FROM dbo.CartItems ci
    JOIN dbo.Showtimes st ON st.ShowtimeID = ci.ShowtimeID
    JOIN dbo.Seats s ON s.SeatID = ci.SeatID
    WHERE ci.UserID = @CartUserID
      AND ci.LockedUntil > SYSUTCDATETIME()
    GROUP BY ci.UserID
)
SELECT
    cs.UserID,
    cs.SeatCount,
    cs.Subtotal,
    p.PromotionCode,
    CASE
        WHEN p.PromotionID IS NULL THEN 0.00
        WHEN p.DiscountType = N'PERCENT'
         AND cs.Subtotal >= p.MinimumPurchase
         THEN CONVERT(DECIMAL(10,2),
              CASE
                  WHEN cs.Subtotal * p.DiscountValue / 100
                       > COALESCE(p.MaximumDiscount, cs.Subtotal)
                  THEN COALESCE(p.MaximumDiscount, cs.Subtotal)
                  ELSE cs.Subtotal * p.DiscountValue / 100
              END)
        WHEN p.DiscountType = N'FIXED'
         AND cs.Subtotal >= p.MinimumPurchase
         THEN CONVERT(DECIMAL(10,2),
              CASE WHEN p.DiscountValue > cs.Subtotal
                   THEN cs.Subtotal
                   ELSE p.DiscountValue
              END)
        ELSE 0.00
    END AS DiscountAmount,
    cs.Subtotal
      - CASE
            WHEN p.PromotionID IS NULL THEN 0.00
            WHEN p.DiscountType = N'PERCENT'
             AND cs.Subtotal >= p.MinimumPurchase
             THEN CONVERT(DECIMAL(10,2),
                  CASE
                      WHEN cs.Subtotal * p.DiscountValue / 100
                           > COALESCE(p.MaximumDiscount, cs.Subtotal)
                      THEN COALESCE(p.MaximumDiscount, cs.Subtotal)
                      ELSE cs.Subtotal * p.DiscountValue / 100
                  END)
            WHEN p.DiscountType = N'FIXED'
             AND cs.Subtotal >= p.MinimumPurchase
             THEN CONVERT(DECIMAL(10,2),
                  CASE WHEN p.DiscountValue > cs.Subtotal
                       THEN cs.Subtotal
                       ELSE p.DiscountValue
                  END)
            ELSE 0.00
        END AS NetAmount
FROM CartSummary cs
LEFT JOIN dbo.Promotions p
    ON p.PromotionCode = @PromotionCode
   AND p.IsActive = 1
   AND SYSUTCDATETIME() BETWEEN p.StartDate AND p.ExpiryDate;
GO

/* 4) รายงานยอดขายและจำนวนตั๋ว แยกตามสาขาและภาพยนตร์ */
WITH BookingByBranchMovie AS
(
    SELECT DISTINCT
        b.BranchName,
        m.ThaiTitle,
        bk.BookingID,
        bk.NetAmount,
        bk.BookingStatus
    FROM dbo.Bookings bk
    JOIN dbo.Showtimes st ON st.ShowtimeID = bk.ShowtimeID
    JOIN dbo.Theaters t ON t.TheaterID = st.TheaterID
    JOIN dbo.Branches b ON b.BranchID = t.BranchID
    JOIN dbo.Movies m ON m.MovieID = st.MovieID
),
TicketCounts AS
(
    SELECT
        br.BranchName,
        mo.ThaiTitle,
        COUNT(*) AS TicketCount
    FROM dbo.BookingSeats bs
    JOIN dbo.Bookings bk ON bk.BookingID = bs.BookingID
    JOIN dbo.Showtimes st ON st.ShowtimeID = bs.ShowtimeID
    JOIN dbo.Theaters th ON th.TheaterID = st.TheaterID
    JOIN dbo.Branches br ON br.BranchID = th.BranchID
    JOIN dbo.Movies mo ON mo.MovieID = st.MovieID
    WHERE bk.BookingStatus = N'Confirmed'
    GROUP BY br.BranchName, mo.ThaiTitle
)
SELECT
    bbm.BranchName,
    bbm.ThaiTitle,
    COALESCE(tc.TicketCount, 0) AS TicketCount,
    CONVERT(DECIMAL(12,2),
        SUM(CASE WHEN bbm.BookingStatus = N'Confirmed'
                 THEN bbm.NetAmount ELSE 0 END)
    ) AS TotalSales
FROM BookingByBranchMovie bbm
LEFT JOIN TicketCounts tc
    ON tc.BranchName = bbm.BranchName
   AND tc.ThaiTitle = bbm.ThaiTitle
WHERE bbm.BookingStatus = N'Confirmed'
GROUP BY bbm.BranchName, bbm.ThaiTitle, tc.TicketCount
ORDER BY bbm.BranchName, bbm.ThaiTitle;
GO
