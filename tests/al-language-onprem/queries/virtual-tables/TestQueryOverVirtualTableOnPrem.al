// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: Query.Open over a system table. BC refuses a query over a table it computes ("virtual table") when the query
//        is opened, not when it is compiled. Some tables it computes elsewhere open as an ordinary table does.
// Probe: every table below was opened on a local BC 28.5 service tier; other BC versions are checked by CI.
// Tables: OnPrem scope.

query 98796 "VTQ OnPrem 2000000020"
{
    elements
    {
        dataitem(Rows; "Drive")
        {
            column(Value; "Drive") { }
        }
    }
}

query 98797 "VTQ OnPrem 2000000022"
{
    elements
    {
        dataitem(Rows; "File")
        {
            column(Value; "Path") { }
        }
    }
}

query 98798 "VTQ OnPrem 2000000028"
{
    elements
    {
        dataitem(Rows; "Table Information")
        {
            column(Value; "Company Name") { }
        }
    }
}

query 98799 "VTQ OnPrem 2000000029"
{
    elements
    {
        dataitem(Rows; "System Object")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 98800 "VTQ OnPrem 2000000044"
{
    elements
    {
        dataitem(Rows; "Permission Range")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 98801 "VTQ OnPrem 2000000048"
{
    elements
    {
        dataitem(Rows; "Database")
        {
            column(Value; "Database Name") { }
        }
    }
}

query 98802 "VTQ OnPrem 2000000055"
{
    elements
    {
        dataitem(Rows; "SID - Account ID")
        {
            column(Value; "SID") { }
        }
    }
}

query 98803 "VTQ OnPrem 2000000097"
{
    elements
    {
        dataitem(Rows; "API Webhook Entity")
        {
            column(Value; "Publisher") { }
        }
    }
}

query 98804 "VTQ OnPrem 2000000103"
{
    elements
    {
        dataitem(Rows; "Debugger Watch Value")
        {
            column(Value; "Call Stack ID") { }
        }
    }
}

query 98805 "VTQ OnPrem 2000000112"
{
    elements
    {
        dataitem(Rows; "Server Instance")
        {
            column(Value; "Server Instance ID") { }
        }
    }
}

query 98806 "VTQ OnPrem 2000000135"
{
    elements
    {
        dataitem(Rows; "Table Synch. Setup")
        {
            column(Value; "Table ID") { }
        }
    }
}

query 98807 "VTQ OnPrem 2000000157"
{
    elements
    {
        dataitem(Rows; "NAV App Extra")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98808 "VTQ OnPrem 2000000171"
{
    elements
    {
        dataitem(Rows; "Page Table Field")
        {
            column(Value; "Page ID") { }
        }
    }
}

query 98809 "VTQ OnPrem 2000000172"
{
    elements
    {
        dataitem(Rows; "Table Field Types")
        {
            column(Value; "Type ID") { }
        }
    }
}

query 98810 "VTQ OnPrem 2000000181"
{
    elements
    {
        dataitem(Rows; "Media")
        {
            column(Value; "ID") { }
        }
    }
}

query 98811 "VTQ OnPrem 2000000204"
{
    elements
    {
        dataitem(Rows; "Page Info And Fields")
        {
            column(Value; "Current Form ID") { }
        }
    }
}

query 98812 "VTQ OnPrem 2000000206"
{
    elements
    {
        dataitem(Rows; "Published Application")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98813 "VTQ OnPrem 2000000207"
{
    elements
    {
        dataitem(Rows; "Application Object Metadata")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98814 "VTQ OnPrem 2000000212"
{
    elements
    {
        dataitem(Rows; "Installed Application")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98815 "VTQ OnPrem 2000000223"
{
    elements
    {
        dataitem(Rows; "Designed Query Obj")
        {
            column(Value; "Object ID") { }
        }
    }
}

query 98816 "VTQ OnPrem 2000000225"
{
    elements
    {
        dataitem(Rows; "Designed Query Management")
        {
            column(Value; "Object ID") { }
        }
    }
}

query 98817 "VTQ OnPrem 2000000227"
{
    elements
    {
        dataitem(Rows; "Extension Execution Info")
        {
            column(Value; "Form ID") { }
        }
    }
}

query 98818 "VTQ OnPrem 2000000229"
{
    elements
    {
        dataitem(Rows; "Report Printer")
        {
            column(Value; "ID") { }
        }
    }
}

query 98819 "VTQ OnPrem 2000000243"
{
    elements
    {
        dataitem(Rows; "Ext. Business Event Definition")
        {
            column(Value; "App Id") { }
        }
    }
}

query 98820 "VTQ OnPrem 2000000244"
{
    elements
    {
        dataitem(Rows; "Extension Database Snapshot")
        {
            column(Value; "App Id") { }
        }
    }
}

#if BC28PLUS
query 98821 "VTQ OnPrem 2000000247"
{
    elements
    {
        dataitem(Rows; "Agent Task Consumption")
        {
            column(Value; "Task Id") { }
        }
    }
}
#endif

query 98822 "VTQ OnPrem 2000000260"
{
    elements
    {
        dataitem(Rows; "Agent")
        {
            column(Value; "User Security ID") { }
        }
    }
}

query 98823 "VTQ OnPrem 2000000264"
{
    elements
    {
        dataitem(Rows; "Agent Task Memory Entry")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98824 "VTQ OnPrem 2000000276"
{
    elements
    {
        dataitem(Rows; "Agent Task Timeline Step")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98825 "VTQ OnPrem 2000000277"
{
    elements
    {
        dataitem(Rows; "Agent Task Timeline Step Det.")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98826 "VTQ OnPrem 2000000278"
{
    elements
    {
        dataitem(Rows; "Agent Task Timeline")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98827 "VTQ OnPrem 2000000282"
{
    elements
    {
        dataitem(Rows; "Agent Task Log Entry")
        {
            column(Value; "Task ID") { }
        }
    }
}

#if BC28PLUS
query 98828 "VTQ OnPrem 2000000300"
{
    elements
    {
        dataitem(Rows; "Database Index")
        {
            column(Value; "TableId") { }
        }
    }
}
#endif

query 98829 "VTQ OnPrem 2000000076"
{
    elements
    {
        dataitem(D; "Web Service") { column(C; "Object Type") { } }
    }
}

query 98830 "VTQ OnPrem 2000000083"
{
    elements
    {
        dataitem(D; "Tenant Profile Setting") { column(C; "App ID") { } }
    }
}

query 98831 "VTQ OnPrem 2000000095"
{
    elements
    {
        dataitem(D; "API Webhook Subscription") { column(C; "Subscription Id") { } }
    }
}

query 98832 "VTQ OnPrem 2000000096"
{
    elements
    {
        dataitem(D; "API Webhook Notification") { column(C; "ID") { } }
    }
}

query 98833 "VTQ OnPrem 2000000098"
{
    elements
    {
        dataitem(D; "API Webhook Notification Aggr") { column(C; "ID") { } }
    }
}

query 98834 "VTQ OnPrem 2000000114"
{
    elements
    {
        dataitem(D; "Document Service") { column(C; "Service ID") { } }
    }
}

query 98835 "VTQ OnPrem 2000000115"
{
    elements
    {
        dataitem(D; "Document Service Scenario") { column(C; "Service Integration") { } }
    }
}

query 98836 "VTQ OnPrem 2000000121"
{
    elements
    {
        dataitem(D; "User Property") { column(C; "User Security ID") { } }
    }
}

query 98837 "VTQ OnPrem 2000000130"
{
    elements
    {
        dataitem(D; "Device") { column(C; "MAC Address") { } }
    }
}

query 98838 "VTQ OnPrem 2000000132"
{
    elements
    {
        dataitem(D; "Entity Text") { column(C; "Company") { } }
    }
}

query 98839 "VTQ OnPrem 2000000144"
{
    elements
    {
        dataitem(D; "Power BI Blob") { column(C; "Id") { } }
    }
}

query 98840 "VTQ OnPrem 2000000145"
{
    elements
    {
        dataitem(D; "Power BI Default Selection") { column(C; "Id") { } }
    }
}

query 98841 "VTQ OnPrem 2000000146"
{
    elements
    {
        dataitem(D; "Intelligent Cloud") { column(C; "Primary Key") { } }
    }
}

query 98842 "VTQ OnPrem 2000000159"
{
    elements
    {
        dataitem(D; "Data Sensitivity") { column(C; "Company Name") { } }
    }
}

query 98843 "VTQ OnPrem 2000000170"
{
    elements
    {
        dataitem(D; "Configuration Package File") { column(C; "Code") { } }
    }
}

query 98844 "VTQ OnPrem 2000000177"
{
    elements
    {
        dataitem(D; "Tenant Profile") { column(C; "App ID") { } }
    }
}

query 98845 "VTQ OnPrem 2000000187"
{
    elements
    {
        dataitem(D; "Tenant Profile Page Metadata") { column(C; "App ID") { } }
    }
}

query 98846 "VTQ OnPrem 2000000194"
{
    elements
    {
        dataitem(D; "Webhook Notification") { column(C; "ID") { } }
    }
}

query 98847 "VTQ OnPrem 2000000199"
{
    elements
    {
        dataitem(D; "Webhook Subscription") { column(C; "Subscription ID") { } }
    }
}

query 98848 "VTQ OnPrem 2000000228"
{
    elements
    {
        dataitem(D; "Report Settings Override") { column(C; "Object ID") { } }
    }
}

query 98849 "VTQ OnPrem 2000000292"
{
    elements
    {
        dataitem(D; "MCP Configuration") { column(C; "Name") { } }
    }
}

query 98850 "VTQ OnPrem 2000000293"
{
    elements
    {
        dataitem(D; "MCP Configuration Tool") { column(C; "ID") { } }
    }
}

#if BC28PLUS
query 98851 "VTQ OnPrem 2000000297"
{
    elements
    {
        dataitem(D; "Agent Creation Control") { column(C; "ID") { } }
    }
}
#endif

codeunit 98796 "Query Over Virtual Table OnPr"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Refusal(): Text
    begin
        exit('A query cannot be based on a virtual table. Please contact your system administrator.');
    end;

    [Test]
    procedure OpenRefused_Drive()
    var
        Q: Query "VTQ OnPrem 2000000020";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_File()
    var
        Q: Query "VTQ OnPrem 2000000022";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_TableInformation()
    var
        Q: Query "VTQ OnPrem 2000000028";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_SystemObject()
    var
        Q: Query "VTQ OnPrem 2000000029";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_PermissionRange()
    var
        Q: Query "VTQ OnPrem 2000000044";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Database()
    var
        Q: Query "VTQ OnPrem 2000000048";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_SIDAccountID()
    var
        Q: Query "VTQ OnPrem 2000000055";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_APIWebhookEntity()
    var
        Q: Query "VTQ OnPrem 2000000097";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_DebuggerWatchValue()
    var
        Q: Query "VTQ OnPrem 2000000103";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_ServerInstance()
    var
        Q: Query "VTQ OnPrem 2000000112";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_TableSynchSetup()
    var
        Q: Query "VTQ OnPrem 2000000135";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_NAVAppExtra()
    var
        Q: Query "VTQ OnPrem 2000000157";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_PageTableField()
    var
        Q: Query "VTQ OnPrem 2000000171";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_TableFieldTypes()
    var
        Q: Query "VTQ OnPrem 2000000172";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_Media()
    var
        Q: Query "VTQ OnPrem 2000000181";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_PageInfoAndFields()
    var
        Q: Query "VTQ OnPrem 2000000204";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_PublishedApplication()
    var
        Q: Query "VTQ OnPrem 2000000206";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ApplicationObjectMetadata()
    var
        Q: Query "VTQ OnPrem 2000000207";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_InstalledApplication()
    var
        Q: Query "VTQ OnPrem 2000000212";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_DesignedQueryObj()
    var
        Q: Query "VTQ OnPrem 2000000223";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_DesignedQueryManagement()
    var
        Q: Query "VTQ OnPrem 2000000225";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExtensionExecutionInfo()
    var
        Q: Query "VTQ OnPrem 2000000227";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ReportPrinter()
    var
        Q: Query "VTQ OnPrem 2000000229";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExtBusinessEventDefinition()
    var
        Q: Query "VTQ OnPrem 2000000243";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExtensionDatabaseSnapshot()
    var
        Q: Query "VTQ OnPrem 2000000244";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#if BC28PLUS

    [Test]
    procedure OpenRefused_AgentTaskConsumption()
    var
        Q: Query "VTQ OnPrem 2000000247";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#endif

    [Test]
    procedure OpenRefused_Agent()
    var
        Q: Query "VTQ OnPrem 2000000260";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskMemoryEntry()
    var
        Q: Query "VTQ OnPrem 2000000264";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskTimelineStep()
    var
        Q: Query "VTQ OnPrem 2000000276";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskTimelineStepDet()
    var
        Q: Query "VTQ OnPrem 2000000277";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskTimeline()
    var
        Q: Query "VTQ OnPrem 2000000278";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskLogEntry()
    var
        Q: Query "VTQ OnPrem 2000000282";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#if BC28PLUS

    [Test]
    procedure OpenRefused_DatabaseIndex()
    var
        Q: Query "VTQ OnPrem 2000000300";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#endif

    [Test]
    procedure OpenAllowed_WebService()
    var
        Q: Query "VTQ OnPrem 2000000076";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantProfileSetting()
    var
        Q: Query "VTQ OnPrem 2000000083";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_APIWebhookSubscription()
    var
        Q: Query "VTQ OnPrem 2000000095";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_APIWebhookNotification()
    var
        Q: Query "VTQ OnPrem 2000000096";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_APIWebhookNotificationAggr()
    var
        Q: Query "VTQ OnPrem 2000000098";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_DocumentService()
    var
        Q: Query "VTQ OnPrem 2000000114";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_DocumentServiceScenario()
    var
        Q: Query "VTQ OnPrem 2000000115";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_UserProperty()
    var
        Q: Query "VTQ OnPrem 2000000121";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_Device()
    var
        Q: Query "VTQ OnPrem 2000000130";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_EntityText()
    var
        Q: Query "VTQ OnPrem 2000000132";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_PowerBIBlob()
    var
        Q: Query "VTQ OnPrem 2000000144";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_PowerBIDefaultSelection()
    var
        Q: Query "VTQ OnPrem 2000000145";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_IntelligentCloud()
    var
        Q: Query "VTQ OnPrem 2000000146";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_DataSensitivity()
    var
        Q: Query "VTQ OnPrem 2000000159";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ConfigurationPackageFile()
    var
        Q: Query "VTQ OnPrem 2000000170";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantProfile()
    var
        Q: Query "VTQ OnPrem 2000000177";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantProfilePageMetadata()
    var
        Q: Query "VTQ OnPrem 2000000187";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_WebhookNotification()
    var
        Q: Query "VTQ OnPrem 2000000194";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_WebhookSubscription()
    var
        Q: Query "VTQ OnPrem 2000000199";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ReportSettingsOverride()
    var
        Q: Query "VTQ OnPrem 2000000228";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_MCPConfiguration()
    var
        Q: Query "VTQ OnPrem 2000000292";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_MCPConfigurationTool()
    var
        Q: Query "VTQ OnPrem 2000000293";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

#if BC28PLUS
    [Test]
    procedure OpenAllowed_AgentCreationControl()
    var
        Q: Query "VTQ OnPrem 2000000297";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;
#endif
}
