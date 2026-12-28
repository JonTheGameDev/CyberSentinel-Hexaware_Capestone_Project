USE CyberSentinelDB;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

PRINT '--- PART 1: valid rows. Expect NO errors ---';
INSERT INTO Analyst (FirstName, LastName, Email) VALUES ('Test','User','test@aegis.example');

INSERT INTO CorrelationRule (RuleName, PatternDescription, WindowSeconds) VALUES ('Test','Test',10);
SELECT Active AS DefaultActive_Expect1 FROM CorrelationRule WHERE RuleID = SCOPE_IDENTITY();

INSERT INTO LogSource (ClientID, SourceName, SourceType) VALUES (1,'Test','Server');
SELECT Status AS DefaultStatus_ExpectActive FROM LogSource WHERE SourceID = SCOPE_IDENTITY();

INSERT INTO SecurityEvent VALUES (1,'Test','Low','Test',SYSUTCDATETIME());

INSERT INTO Incident (ClientID, RuleID, Severity, RaisedAt) VALUES (1,1,'Low',SYSUTCDATETIME());
SELECT Status AS DefaultStatus_ExpectOpen FROM Incident WHERE IncidentID = SCOPE_IDENTITY();

PRINT '--- PART 2: bad rows. Expect 11 errors ---';
-- Unique
INSERT INTO Analyst (FirstName, LastName, Email) VALUES ('T','U','asha@aegis.example');
-- Checks
INSERT INTO CorrelationRule (RuleName, PatternDescription, WindowSeconds) VALUES ('T','T',0);
INSERT INTO LogSource VALUES (1,'T','Server','Broken');
INSERT INTO SecurityEvent VALUES (1,'T','Huge','T',SYSUTCDATETIME());
INSERT INTO Incident VALUES (1,1,'Huge',SYSUTCDATETIME(),'Open',1);
INSERT INTO Incident VALUES (1,1,'Low',SYSUTCDATETIME(),'Lost',1);
-- Foreign keys (999 does not exist)
INSERT INTO LogSource VALUES (999,'T','Server','Active');
INSERT INTO SecurityEvent VALUES (999,'T','Low','T',SYSUTCDATETIME());
INSERT INTO Incident VALUES (999,1,'Low',SYSUTCDATETIME(),'Open',1);
INSERT INTO Incident VALUES (1,999,'Low',SYSUTCDATETIME(),'Open',1);
INSERT INTO Incident VALUES (1,1,'Low',SYSUTCDATETIME(),'Open',999);

ROLLBACK TRANSACTION;
PRINT '--- Done. Test rows removed ---';
