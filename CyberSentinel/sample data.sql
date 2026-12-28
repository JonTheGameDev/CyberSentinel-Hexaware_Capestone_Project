
USE CyberSentinelDB;
GO
INSERT INTO Client (CompanyName) VALUES
('Acme Retail'),('Bluewave Logistics'),('Cedar Health'),('Delta Finance'),('Evergreen Foods'),
('Falcon Motors'),('Granite Insurance'),('Harbor Textiles'),('Ionix Labs'),('Juniper Schools');

INSERT INTO Analyst (FirstName, LastName, Email) VALUES
('Asha','Raman','asha@aegis.example'),('Bala','Kumar','bala@aegis.example'),
('Charu','Nair','charu@aegis.example'),('Dev','Shah','dev@aegis.example'),
('Esha','Iyer','esha@aegis.example'),('Farid','Khan','farid@aegis.example'),
('Gita','Menon','gita@aegis.example'),('Hari','Das','hari@aegis.example'),
('Indu','Rao','indu@aegis.example'),('John','Paul','john@aegis.example');

INSERT INTO CorrelationRule (RuleName, PatternDescription, WindowSeconds) VALUES
('Brute force','5 failed logins',60),('Breach after brute force','Failed logins then success',120),
('Port scan','20 blocked ports',30),('Privilege escalation','Login then role change',300),
('Data exfiltration','Large outbound transfers',600),('Malware beacon','Repeated calls to one host',300),
('Lateral movement','Logins across many hosts',180),('Log tampering','Audit log cleared',60),
('Account creation','New admin after login',300),('Web attack','Repeated injection attempts',60);

INSERT INTO LogSource (ClientID, SourceName, SourceType) VALUES
(1,'acme-fw','Firewall'),(2,'blue-srv','Server'),(3,'cedar-ep','Endpoint'),(4,'delta-fw','Firewall'),
(5,'ever-srv','Server'),(6,'falcon-ep','Endpoint'),(7,'granite-fw','Firewall'),(8,'harbor-srv','Server'),
(9,'ionix-ep','Endpoint'),(10,'juniper-fw','Firewall'),(1,'acme-srv','Server'),(2,'blue-ep','Endpoint');
UPDATE LogSource SET Status = 'Offline' WHERE SourceID = 10;

WITH n AS (
    SELECT TOP (200) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i FROM sys.all_objects
)
INSERT INTO SecurityEvent (SourceID, EventType, Severity, RawMessage, OccurredAt)
SELECT 1 + i % 12,
       CHOOSE(1 + i % 4, 'LOGIN_FAILED','LOGIN_SUCCESS','PORT_BLOCKED','FILE_ACCESS'),
       CHOOSE(1 + i % 5, 'Low','Low','Medium','High','Critical'),
       CONCAT('Sample event ', i),
       DATEADD(SECOND, -CAST(i AS INT) - IIF(1 + i % 12 = 10, 86400, 0), SYSUTCDATETIME())
FROM n;

INSERT INTO Incident (ClientID, RuleID, Severity, RaisedAt, Status, AssignedAnalystID) VALUES
(1,1,'High',SYSUTCDATETIME(),'Open',NULL),(1,3,'Medium',SYSUTCDATETIME(),'Assigned',1),
(1,5,'Critical',SYSUTCDATETIME(),'Open',NULL),(2,2,'Critical',SYSUTCDATETIME(),'Assigned',2),
(2,4,'Low',SYSUTCDATETIME(),'Closed',3),(3,6,'High',SYSUTCDATETIME(),'Open',NULL),
(4,7,'Medium',SYSUTCDATETIME(),'Assigned',4),(5,8,'High',SYSUTCDATETIME(),'Closed',5),
(6,9,'Low',SYSUTCDATETIME(),'Open',NULL),(7,10,'Medium',SYSUTCDATETIME(),'Open',NULL);
GO
