USE CyberSentinelDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
IF @@TRANCOUNT > 0 ROLLBACK;

DECLARE @tests TABLE (Id INT IDENTITY, Test NVARCHAR(100), Sql NVARCHAR(MAX),
                      RejectedBy NVARCHAR(100), Result NVARCHAR(4), Message NVARCHAR(2048));
INSERT INTO @tests (Test, Sql, RejectedBy) VALUES
('Unique email: valid', N'INSERT Analyst VALUES (''T'',''U'',''new@aegis.example'')', NULL),
('Unique email: duplicate', N'INSERT Analyst VALUES (''T'',''U'',''asha@aegis.example'')', 'UQ_Analyst_Email'),
('Window: valid', N'INSERT CorrelationRule (RuleName,PatternDescription,WindowSeconds) VALUES (''T'',''T'',10)', NULL),
('Window: zero', N'INSERT CorrelationRule (RuleName,PatternDescription,WindowSeconds) VALUES (''T'',''T'',0)', 'CK_Rule_Window'),
('Source status and client: valid', N'INSERT LogSource VALUES (1,''T'',''Server'',''Active'')', NULL),
('Source status: invalid', N'INSERT LogSource VALUES (1,''T'',''Server'',''Broken'')', 'CK_LogSource_Status'),
('Source client: missing', N'INSERT LogSource VALUES (999,''T'',''Server'',''Active'')', 'FK_LogSource_Client'),
('Event severity and source: valid', N'INSERT SecurityEvent VALUES (1,''T'',''Low'',''T'',SYSUTCDATETIME())', NULL),
('Event severity: invalid', N'INSERT SecurityEvent VALUES (1,''T'',''Huge'',''T'',SYSUTCDATETIME())', 'CK_Event_Severity'),
('Event source: missing', N'INSERT SecurityEvent VALUES (999,''T'',''Low'',''T'',SYSUTCDATETIME())', 'FK_Event_Source'),
('Incident: valid', N'INSERT Incident VALUES (1,1,''Low'',SYSUTCDATETIME(),''Open'',1)', NULL),
('Incident severity: invalid', N'INSERT Incident VALUES (1,1,''Huge'',SYSUTCDATETIME(),''Open'',1)', 'CK_Incident_Severity'),
('Incident status: invalid', N'INSERT Incident VALUES (1,1,''Low'',SYSUTCDATETIME(),''Lost'',1)', 'CK_Incident_Status'),
('Incident client: missing', N'INSERT Incident VALUES (999,1,''Low'',SYSUTCDATETIME(),''Open'',1)', 'FK_Incident_Client'),
('Incident rule: missing', N'INSERT Incident VALUES (1,999,''Low'',SYSUTCDATETIME(),''Open'',1)', 'FK_Incident_Rule'),
('Incident analyst: missing', N'INSERT Incident VALUES (1,1,''Low'',SYSUTCDATETIME(),''Open'',999)', 'FK_Incident_Analyst'),
('Default source status', N'INSERT LogSource (ClientID,SourceName,SourceType) VALUES (1,''D'',''Server'');
IF NOT EXISTS (SELECT 1 FROM LogSource WHERE SourceID=SCOPE_IDENTITY() AND Status=''Active'') THROW 50001,''Wrong default'',1;', NULL),
('Default rule active', N'INSERT CorrelationRule (RuleName,PatternDescription,WindowSeconds) VALUES (''D'',''D'',5);
IF NOT EXISTS (SELECT 1 FROM CorrelationRule WHERE RuleID=SCOPE_IDENTITY() AND Active=1) THROW 50001,''Wrong default'',1;', NULL),
('Default incident status', N'INSERT Incident (ClientID,RuleID,Severity,RaisedAt) VALUES (1,1,''Low'',SYSUTCDATETIME());
IF NOT EXISTS (SELECT 1 FROM Incident WHERE IncidentID=SCOPE_IDENTITY() AND Status=''Open'') THROW 50001,''Wrong default'',1;', NULL);

DECLARE @id INT = 1, @last INT = (SELECT MAX(Id) FROM @tests),
        @name NVARCHAR(100), @sql NVARCHAR(MAX), @by NVARCHAR(100),
        @result NVARCHAR(4), @msg NVARCHAR(2048);

WHILE @id <= @last
BEGIN
    SELECT @name = Test, @sql = Sql, @by = RejectedBy, @result = 'FAIL', @msg = NULL
    FROM @tests WHERE Id = @id;

    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC sp_executesql @sql;
        IF @by IS NULL SET @result = 'PASS';
    END TRY
    BEGIN CATCH
        SET @msg = ERROR_MESSAGE();
        IF CHARINDEX(@by, @msg) > 0 SET @result = 'PASS';
    END CATCH;
    IF @@TRANCOUNT > 0 ROLLBACK;

    UPDATE @tests SET Result = @result, Message = @msg WHERE Id = @id;
    PRINT CONCAT(@result, ' - ', @name, IIF(@result = 'FAIL', CONCAT(': ', @msg), ''));
    SET @id += 1;
END;

SELECT Test, Result, Message FROM @tests ORDER BY Id;
