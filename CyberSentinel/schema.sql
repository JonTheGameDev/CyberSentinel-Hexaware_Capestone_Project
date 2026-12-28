CREATE DATABASE CyberSentinelDB;
GO
USE CyberSentinelDB;
GO
CREATE TABLE Client (
    ClientID INT IDENTITY(1,1) CONSTRAINT PK_Client PRIMARY KEY,
    CompanyName NVARCHAR(100) NOT NULL
);
CREATE TABLE Analyst (
    AnalystID INT IDENTITY(1,1) CONSTRAINT PK_Analyst PRIMARY KEY,
    FirstName NVARCHAR(50)  NOT NULL,
    LastName  NVARCHAR(50)  NOT NULL,
    Email     NVARCHAR(100) NOT NULL CONSTRAINT UQ_Analyst_Email UNIQUE
);
CREATE TABLE CorrelationRule (
    RuleID             INT IDENTITY(1,1) CONSTRAINT PK_Rule PRIMARY KEY,
    RuleName           NVARCHAR(100) NOT NULL,
    PatternDescription NVARCHAR(300) NOT NULL,
    WindowSeconds      INT NOT NULL CONSTRAINT CK_Rule_Window CHECK (WindowSeconds > 0),
    Active             BIT NOT NULL CONSTRAINT DF_Rule_Active DEFAULT 1
);
CREATE TABLE LogSource (
    SourceID   INT IDENTITY(1,1) CONSTRAINT PK_LogSource PRIMARY KEY,
    ClientID   INT NOT NULL CONSTRAINT FK_LogSource_Client REFERENCES Client(ClientID),
    SourceName NVARCHAR(100) NOT NULL,
    SourceType NVARCHAR(30)  NOT NULL,
    Status     NVARCHAR(20)  NOT NULL CONSTRAINT DF_LogSource_Status DEFAULT 'Active'
               CONSTRAINT CK_LogSource_Status CHECK (Status IN ('Active','Offline','Suppressed'))
);
CREATE TABLE SecurityEvent (
    EventID    BIGINT IDENTITY(1,1) CONSTRAINT PK_Event PRIMARY KEY,
    SourceID   INT NOT NULL CONSTRAINT FK_Event_Source REFERENCES LogSource(SourceID),
    EventType  NVARCHAR(50)  NOT NULL,
    Severity   NVARCHAR(20)  NOT NULL
               CONSTRAINT CK_Event_Severity CHECK (Severity IN ('Low','Medium','High','Critical')),
    RawMessage NVARCHAR(500) NOT NULL,
    OccurredAt DATETIME2(6)  NOT NULL
);
CREATE INDEX IX_Event_Source_Time ON SecurityEvent (SourceID, OccurredAt);
CREATE TABLE Incident (
    IncidentID INT IDENTITY(1,1) CONSTRAINT PK_Incident PRIMARY KEY,
    ClientID   INT NOT NULL CONSTRAINT FK_Incident_Client REFERENCES Client(ClientID),
    RuleID     INT NOT NULL CONSTRAINT FK_Incident_Rule REFERENCES CorrelationRule(RuleID),
    Severity   NVARCHAR(20) NOT NULL
               CONSTRAINT CK_Incident_Severity CHECK (Severity IN ('Low','Medium','High','Critical')),
    RaisedAt   DATETIME2(6) NOT NULL,
    Status     NVARCHAR(20) NOT NULL CONSTRAINT DF_Incident_Status DEFAULT 'Open'
               CONSTRAINT CK_Incident_Status CHECK (Status IN ('Open','Assigned','Closed')),
    AssignedAnalystID INT NULL CONSTRAINT FK_Incident_Analyst REFERENCES Analyst(AnalystID)
);
GO
