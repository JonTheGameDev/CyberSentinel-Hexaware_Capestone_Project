USE CyberSentinelDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
IF @@TRANCOUNT > 0 ROLLBACK;
DROP TABLE IF EXISTS #Results;
DROP PROCEDURE IF EXISTS #Check;
CREATE TABLE #Results (Test NVARCHAR(100), Result NVARCHAR(4), Message NVARCHAR(2048));
GO
CREATE PROCEDURE #Check @test NVARCHAR(100), @sql NVARCHAR(MAX), @rejectedBy NVARCHAR(100) = NULL
AS
BEGIN
    DECLARE @result NVARCHAR(4) = 'FAIL', @msg NVARCHAR(2048) = NULL;
    BEGIN TRY
        EXEC sp_executesql @sql;
        IF @rejectedBy IS NULL SET @result = 'PASS';
    END TRY
    BEGIN CATCH
        SET @msg = ERROR_MESSAGE();
        IF CHARINDEX(@rejectedBy, @msg) > 0 SET @result = 'PASS';
    END CATCH;
    INSERT INTO #Results VALUES (@test, @result, @msg);
END
GO
BEGIN TRANSACTION;

EXEC #Check 'Unique email: valid', N'INSERT Analyst VALUES (''T'',''U'',''new@aegis.example'')';
EXEC #Check 'Unique email: duplicate', N'INSERT Analyst VALUES (''T'',''U'',''asha@aegis.example'')', 'UQ_Analyst_Email';

EXEC #Check 'Window: valid', N'INSERT CorrelationRule (RuleName,PatternDescription,WindowSeconds) VALUES (''T'',''T'',10)';
EXEC #Check 'Window: zero', N'INSERT CorrelationRule (RuleName,PatternDescription,WindowSeconds) VALUES (''T'',''T'',0)', 'CK_Rule_Window';

EXEC #Check 'Source status and client: valid', N'INSERT LogSource VALUES (1,''T'',''Server'',''Active'')';
EXEC #Check 'Source status: invalid', N'INSERT LogSource VALUES (1,''T'',''Server'',''Broken'')', 'CK_LogSource_Status';
EXEC #Check 'Source client: missing', N'INSERT LogSource VALUES (999,''T'',''Server'',''Active'')', 'FK_LogSource_Client';

EXEC #Check 'Event severity and source: valid', N'INSERT SecurityEvent VALUES (1,''T'',''Low'',''T'',SYSUTCDATETIME())';
EXEC #Check 'Event severity: invalid', N'INSERT SecurityEvent VALUES (1,''T'',''Huge'',''T'',SYSUTCDATETIME())', 'CK_Event_Severity';
EXEC #Check 'Event source: missing', N'INSERT SecurityEvent VALUES (999,''T'',''Low'',''T'',SYSUTCDATETIME())', 'FK_Event_Source';

EXEC #Check 'Incident: valid', N'INSERT Incident VALUES (1,1,''Low'',SYSUTCDATETIME(),''Open'',1)';
EXEC #Check 'Incident severity: invalid', N'INSERT Incident VALUES (1,1,''Huge'',SYSUTCDATETIME(),''Open'',1)', 'CK_Incident_Severity';
EXEC #Check 'Incident status: invalid', N'INSERT Incident VALUES (1,1,''Low'',SYSUTCDATETIME(),''Lost'',1)', 'CK_Incident_Status';
EXEC #Check 'Incident client: missing', N'INSERT Incident VALUES (999,1,''Low'',SYSUTCDATETIME(),''Open'',1)', 'FK_Incident_Client';
EXEC #Check 'Incident rule: missing', N'INSERT Incident VALUES (1,999,''Low'',SYSUTCDATETIME(),''Open'',1)', 'FK_Incident_Rule';
EXEC #Check 'Incident analyst: missing', N'INSERT Incident VALUES (1,1,''Low'',SYSUTCDATETIME(),''Open'',999)', 'FK_Incident_Analyst';

-- Defaults: omit the column, then check the stored value.
EXEC #Check 'Default source status', N'INSERT LogSource (ClientID,SourceName,SourceType) VALUES (1,''D'',''Server'');
IF NOT EXISTS (SELECT 1 FROM LogSource WHERE SourceID=SCOPE_IDENTITY() AND Status=''Active'') THROW 50001,''Wrong default'',1;';
EXEC #Check 'Default rule active', N'INSERT CorrelationRule (RuleName,PatternDescription,WindowSeconds) VALUES (''D'',''D'',5);
IF NOT EXISTS (SELECT 1 FROM CorrelationRule WHERE RuleID=SCOPE_IDENTITY() AND Active=1) THROW 50001,''Wrong default'',1;';
EXEC #Check 'Default incident status', N'INSERT Incident (ClientID,RuleID,Severity,RaisedAt) VALUES (1,1,''Low'',SYSUTCDATETIME());
IF NOT EXISTS (SELECT 1 FROM Incident WHERE IncidentID=SCOPE_IDENTITY() AND Status=''Open'') THROW 50001,''Wrong default'',1;';

ROLLBACK TRANSACTION;
SELECT * FROM #Results;
DROP TABLE #Results;
DROP PROCEDURE #Check;
GO