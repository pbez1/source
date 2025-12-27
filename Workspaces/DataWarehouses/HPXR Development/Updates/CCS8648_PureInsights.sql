
/*

Script:
Created:  2/14/2019  Jody Pilsworth

Change Log:
2/14/2019		JEP		Created


*/


USE PureInsights
GO

DROP TABLE IF EXISTS dbo.agent_summary;
Create Table dbo.agent_summary ( 
conversationId varchar(36),
conversationStartTime datetime2,
interactStartTime datetime2,
userId varchar(36),
userName varchar(100),
queueName varchar(200),
campaignName varchar(200),
direction varchar(100),
ani varchar(100),
dnis varchar(100),
mediaType varchar(100),
holdCount integer,
answeredFlag integer,
transferCount integer,
alertDuration integer,
holdDuration integer,
interactDuration integer,
wrapupDuration integer,
dialingDuration integer,
contactingDuration integer,
--wrapupDuration integer,		-- Dup entry!!
firstWrapupCodeName varchar(200)
);

DROP TABLE IF EXISTS dbo.audio_quality;
Create Table dbo.audio_quality ( 
conversationid varchar(36),
participantid varchar(36),
conversationStartTime datetime2,
conversationEndTime datetime2,
purpose varchar(100),
userid varchar(36),
participantname varchar(100),
codec varchar(100),
edgeid varchar(36),
username varchar(100),
underrunpackets integer,
maxLatencyMs integer,
overrunPackets integer,
minMos decimal(12,5),
minRFactor decimal(12,4),
invalidPackets integer,
discardedPackets integer,
receivedPackets integer,
duplicatePackets integer
);

DROP TABLE IF EXISTS dbo.configuration_objects;
Create Table dbo.configuration_objects ( 
id varchar(36),
[name] varchar(200),
[type] varchar(100)
);

DROP TABLE IF EXISTS dbo.conversation_attributes;
Create Table dbo.conversation_attributes ( 
conversationId varchar(36),
participantId varchar(36),
[key] varchar(100),
[value] varchar(100),
purpose varchar(100),
userId varchar(36),
participantName varchar(100),
participantStartTime datetime2,
participantEndTime datetime2
);

DROP TABLE IF EXISTS dbo.conversations;
Create Table dbo.conversations ( 
conversationId varchar(36),
conversationStartTime datetime2,
conversationEndTime datetime2,
duration integer
);

DROP TABLE IF EXISTS dbo.conversations_detail;
Create Table dbo.conversations_detail ( 
conversationId varchar(36),
conversationStartTime datetime2,
conversationEndTime datetime2,
segmentStartTime datetime2,
segmentEndTime datetime2,
segmentDuration integer,
userId varchar(36),
participantName varchar(100),
purpose varchar(100),
duration integer,
segmentType varchar(200),
ani varchar(50),
dnis varchar(50),
direction varchar(50),
sessionId varchar(36),
mediaType varchar(50),
disconnectType varchar(50),
wrapupCodeName varchar(200),
queueName varchar(200),
userName varchar(100),
campaignName varchar(200)
);

DROP TABLE IF EXISTS dbo.evaluations;
Create Table dbo.evaluations ( 
agentId varchar(36),
agentName varchar(100),
evaluatorName varchar(100),
evaluationFormName varchar(200),
questionGroupName varchar(200),
questionText varchar(1000),
answerText varchar(1000),
questionScore integer,
assignedDate datetime2,
changedDate datetime2,
releaseDate datetime2,
[status] varchar(50),
conversationId varchar(36),
failedKillQuestion tinyint,
agentHasRead tinyint,
neverRelease tinyint,
totalevaluationscore integer,
totalevaluationcriticalscore integer
);

DROP TABLE IF EXISTS dbo.participants;
Create Table dbo.participants ( 
conversationId varchar(36),
participantId varchar(36),
participantStartTime datetime2,
participantEndTime datetime2,
purpose varchar(50),
userId varchar(36),
participantName varchar(100),
participantDuration integer
);

DROP TABLE IF EXISTS dbo.primary_presence ;
Create Table dbo.primary_presence ( 
userId varchar(36),
userName varchar(100),
presenceStartTime datetime2,
presenceEndTime datetime2,
duration integer,
systemPresence varchar(200),
organizationPresence varchar(200)
);

DROP TABLE IF EXISTS dbo.routing_status;
Create Table dbo.routing_status ( 
userId varchar(36),
userName varchar(100),
statusStartTime datetime2,
statusEndTime datetime2,
duration integer,
routingStatus varchar(200)
);

DROP TABLE IF EXISTS dbo.segments;
Create Table dbo.segments ( 
conversationId varchar(36),
participantId varchar(36),
sessionId varchar(36),
segmentStartTime datetime2,
segmentEndTime datetime2,
segmentDuration integer,
segmentType varchar(100),
queueId varchar(36),
wrapupCode varchar(200),
wrapupNote varchar(2000),
disconnectType varchar(50),
[subject] varchar(100),
conference tinyint
);

DROP TABLE IF EXISTS dbo.sessions;
Create Table dbo.sessions ( 
conversationId varchar(36),
participantId varchar(36),
sessionId varchar(36),
sessionStartTime datetime2,
sessionEndTime datetime2,
mediaType varchar(50),
ani varchar(50),
dnis varchar(50),
direction varchar(50),
sessionDuration integer
);

GO

