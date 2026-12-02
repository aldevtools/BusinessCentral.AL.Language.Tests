table 54353 "LT WP Fresh"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 54354 "LT WP Cache A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WP_01_WSN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSN";
    begin
        Observer.Observe('WSN loaded', Cache.Value('loaded'));
        Observer.Observe('WSN loads', Cache.Value('loads'));
        Observer.Observe('WSN asked', Cache.Value('asked'));
        Observer.Observe('WSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSN load before login', Cache.Value('load before login'));
        Observer.Observe('WSN rows', Cache.Value('rows'));
        Observer.Observe('WSN setup row', Cache.Value('setup row'));
        Observer.Observe('WSN write row', Cache.Value('write row'));
        Observer.Observe('WSN login row', Cache.Value('login row'));
        Observer.Observe('WSN test row', Cache.Value('test row'));
        Observer.Observe('WSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSN login writes', Cache.Value('login writes'));
        Observer.Observe('WSN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_02_WEN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEN";
    begin
        Observer.Observe('WEN loaded', Cache.Value('loaded'));
        Observer.Observe('WEN loads', Cache.Value('loads'));
        Observer.Observe('WEN asked', Cache.Value('asked'));
        Observer.Observe('WEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEN load before login', Cache.Value('load before login'));
        Observer.Observe('WEN rows', Cache.Value('rows'));
        Observer.Observe('WEN setup row', Cache.Value('setup row'));
        Observer.Observe('WEN write row', Cache.Value('write row'));
        Observer.Observe('WEN login row', Cache.Value('login row'));
        Observer.Observe('WEN test row', Cache.Value('test row'));
        Observer.Observe('WEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEN login writes', Cache.Value('login writes'));
        Observer.Observe('WEN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_03_DSN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSN";
    begin
        Observer.Observe('DSN loaded', Cache.Value('loaded'));
        Observer.Observe('DSN loads', Cache.Value('loads'));
        Observer.Observe('DSN asked', Cache.Value('asked'));
        Observer.Observe('DSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSN load before login', Cache.Value('load before login'));
        Observer.Observe('DSN rows', Cache.Value('rows'));
        Observer.Observe('DSN setup row', Cache.Value('setup row'));
        Observer.Observe('DSN write row', Cache.Value('write row'));
        Observer.Observe('DSN login row', Cache.Value('login row'));
        Observer.Observe('DSN test row', Cache.Value('test row'));
        Observer.Observe('DSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSN login writes', Cache.Value('login writes'));
        Observer.Observe('DSN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_04_DEN()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEN";
    begin
        Observer.Observe('DEN loaded', Cache.Value('loaded'));
        Observer.Observe('DEN loads', Cache.Value('loads'));
        Observer.Observe('DEN asked', Cache.Value('asked'));
        Observer.Observe('DEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEN load before login', Cache.Value('load before login'));
        Observer.Observe('DEN rows', Cache.Value('rows'));
        Observer.Observe('DEN setup row', Cache.Value('setup row'));
        Observer.Observe('DEN write row', Cache.Value('write row'));
        Observer.Observe('DEN login row', Cache.Value('login row'));
        Observer.Observe('DEN test row', Cache.Value('test row'));
        Observer.Observe('DEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEN login writes', Cache.Value('login writes'));
        Observer.Observe('DEN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_05_WSL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSL";
    begin
        Observer.Observe('WSL loaded', Cache.Value('loaded'));
        Observer.Observe('WSL loads', Cache.Value('loads'));
        Observer.Observe('WSL asked', Cache.Value('asked'));
        Observer.Observe('WSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSL load before login', Cache.Value('load before login'));
        Observer.Observe('WSL rows', Cache.Value('rows'));
        Observer.Observe('WSL setup row', Cache.Value('setup row'));
        Observer.Observe('WSL write row', Cache.Value('write row'));
        Observer.Observe('WSL login row', Cache.Value('login row'));
        Observer.Observe('WSL test row', Cache.Value('test row'));
        Observer.Observe('WSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSL login writes', Cache.Value('login writes'));
        Observer.Observe('WSL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_06_WEL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEL";
    begin
        Observer.Observe('WEL loaded', Cache.Value('loaded'));
        Observer.Observe('WEL loads', Cache.Value('loads'));
        Observer.Observe('WEL asked', Cache.Value('asked'));
        Observer.Observe('WEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEL load before login', Cache.Value('load before login'));
        Observer.Observe('WEL rows', Cache.Value('rows'));
        Observer.Observe('WEL setup row', Cache.Value('setup row'));
        Observer.Observe('WEL write row', Cache.Value('write row'));
        Observer.Observe('WEL login row', Cache.Value('login row'));
        Observer.Observe('WEL test row', Cache.Value('test row'));
        Observer.Observe('WEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEL login writes', Cache.Value('login writes'));
        Observer.Observe('WEL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_07_DSL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSL";
    begin
        Observer.Observe('DSL loaded', Cache.Value('loaded'));
        Observer.Observe('DSL loads', Cache.Value('loads'));
        Observer.Observe('DSL asked', Cache.Value('asked'));
        Observer.Observe('DSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSL load before login', Cache.Value('load before login'));
        Observer.Observe('DSL rows', Cache.Value('rows'));
        Observer.Observe('DSL setup row', Cache.Value('setup row'));
        Observer.Observe('DSL write row', Cache.Value('write row'));
        Observer.Observe('DSL login row', Cache.Value('login row'));
        Observer.Observe('DSL test row', Cache.Value('test row'));
        Observer.Observe('DSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSL login writes', Cache.Value('login writes'));
        Observer.Observe('DSL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_08_DEL()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEL";
    begin
        Observer.Observe('DEL loaded', Cache.Value('loaded'));
        Observer.Observe('DEL loads', Cache.Value('loads'));
        Observer.Observe('DEL asked', Cache.Value('asked'));
        Observer.Observe('DEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEL load before login', Cache.Value('load before login'));
        Observer.Observe('DEL rows', Cache.Value('rows'));
        Observer.Observe('DEL setup row', Cache.Value('setup row'));
        Observer.Observe('DEL write row', Cache.Value('write row'));
        Observer.Observe('DEL login row', Cache.Value('login row'));
        Observer.Observe('DEL test row', Cache.Value('test row'));
        Observer.Observe('DEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEL login writes', Cache.Value('login writes'));
        Observer.Observe('DEL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_09_TestWrites()
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "LT WP Fresh";
        CWSN: Codeunit "LT WP Cache WSN";
        CWEN: Codeunit "LT WP Cache WEN";
        CDSN: Codeunit "LT WP Cache DSN";
        CDEN: Codeunit "LT WP Cache DEN";
        CWSL: Codeunit "LT WP Cache WSL";
        CWEL: Codeunit "LT WP Cache WEL";
        CDSL: Codeunit "LT WP Cache DSL";
        CDEL: Codeunit "LT WP Cache DEL";
    begin
        Fresh.DeleteAll();
        CWSN.TestWrite();
        CWEN.TestWrite();
        CDSN.TestWrite();
        CDEN.TestWrite();
        CWSL.TestWrite();
        CWEL.TestWrite();
        CDSL.TestWrite();
        CDEL.TestWrite();
        Observer.Observe('writes done', 'Yes');
        Observer.Finish();
    end;

    [Test]
    procedure WP_10_WSN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSN";
    begin
        Observer.Observe('WSN loaded', Cache.Value('loaded'));
        Observer.Observe('WSN loads', Cache.Value('loads'));
        Observer.Observe('WSN asked', Cache.Value('asked'));
        Observer.Observe('WSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSN load before login', Cache.Value('load before login'));
        Observer.Observe('WSN rows', Cache.Value('rows'));
        Observer.Observe('WSN setup row', Cache.Value('setup row'));
        Observer.Observe('WSN write row', Cache.Value('write row'));
        Observer.Observe('WSN login row', Cache.Value('login row'));
        Observer.Observe('WSN test row', Cache.Value('test row'));
        Observer.Observe('WSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSN login writes', Cache.Value('login writes'));
        Observer.Observe('WSN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_11_WEN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEN";
    begin
        Observer.Observe('WEN loaded', Cache.Value('loaded'));
        Observer.Observe('WEN loads', Cache.Value('loads'));
        Observer.Observe('WEN asked', Cache.Value('asked'));
        Observer.Observe('WEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEN load before login', Cache.Value('load before login'));
        Observer.Observe('WEN rows', Cache.Value('rows'));
        Observer.Observe('WEN setup row', Cache.Value('setup row'));
        Observer.Observe('WEN write row', Cache.Value('write row'));
        Observer.Observe('WEN login row', Cache.Value('login row'));
        Observer.Observe('WEN test row', Cache.Value('test row'));
        Observer.Observe('WEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEN login writes', Cache.Value('login writes'));
        Observer.Observe('WEN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_12_DSN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSN";
    begin
        Observer.Observe('DSN loaded', Cache.Value('loaded'));
        Observer.Observe('DSN loads', Cache.Value('loads'));
        Observer.Observe('DSN asked', Cache.Value('asked'));
        Observer.Observe('DSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSN load before login', Cache.Value('load before login'));
        Observer.Observe('DSN rows', Cache.Value('rows'));
        Observer.Observe('DSN setup row', Cache.Value('setup row'));
        Observer.Observe('DSN write row', Cache.Value('write row'));
        Observer.Observe('DSN login row', Cache.Value('login row'));
        Observer.Observe('DSN test row', Cache.Value('test row'));
        Observer.Observe('DSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSN login writes', Cache.Value('login writes'));
        Observer.Observe('DSN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_13_DEN_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEN";
    begin
        Observer.Observe('DEN loaded', Cache.Value('loaded'));
        Observer.Observe('DEN loads', Cache.Value('loads'));
        Observer.Observe('DEN asked', Cache.Value('asked'));
        Observer.Observe('DEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEN load before login', Cache.Value('load before login'));
        Observer.Observe('DEN rows', Cache.Value('rows'));
        Observer.Observe('DEN setup row', Cache.Value('setup row'));
        Observer.Observe('DEN write row', Cache.Value('write row'));
        Observer.Observe('DEN login row', Cache.Value('login row'));
        Observer.Observe('DEN test row', Cache.Value('test row'));
        Observer.Observe('DEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEN login writes', Cache.Value('login writes'));
        Observer.Observe('DEN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_14_WSL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSL";
    begin
        Observer.Observe('WSL loaded', Cache.Value('loaded'));
        Observer.Observe('WSL loads', Cache.Value('loads'));
        Observer.Observe('WSL asked', Cache.Value('asked'));
        Observer.Observe('WSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSL load before login', Cache.Value('load before login'));
        Observer.Observe('WSL rows', Cache.Value('rows'));
        Observer.Observe('WSL setup row', Cache.Value('setup row'));
        Observer.Observe('WSL write row', Cache.Value('write row'));
        Observer.Observe('WSL login row', Cache.Value('login row'));
        Observer.Observe('WSL test row', Cache.Value('test row'));
        Observer.Observe('WSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSL login writes', Cache.Value('login writes'));
        Observer.Observe('WSL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_15_WEL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEL";
    begin
        Observer.Observe('WEL loaded', Cache.Value('loaded'));
        Observer.Observe('WEL loads', Cache.Value('loads'));
        Observer.Observe('WEL asked', Cache.Value('asked'));
        Observer.Observe('WEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEL load before login', Cache.Value('load before login'));
        Observer.Observe('WEL rows', Cache.Value('rows'));
        Observer.Observe('WEL setup row', Cache.Value('setup row'));
        Observer.Observe('WEL write row', Cache.Value('write row'));
        Observer.Observe('WEL login row', Cache.Value('login row'));
        Observer.Observe('WEL test row', Cache.Value('test row'));
        Observer.Observe('WEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEL login writes', Cache.Value('login writes'));
        Observer.Observe('WEL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_16_DSL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSL";
    begin
        Observer.Observe('DSL loaded', Cache.Value('loaded'));
        Observer.Observe('DSL loads', Cache.Value('loads'));
        Observer.Observe('DSL asked', Cache.Value('asked'));
        Observer.Observe('DSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSL load before login', Cache.Value('load before login'));
        Observer.Observe('DSL rows', Cache.Value('rows'));
        Observer.Observe('DSL setup row', Cache.Value('setup row'));
        Observer.Observe('DSL write row', Cache.Value('write row'));
        Observer.Observe('DSL login row', Cache.Value('login row'));
        Observer.Observe('DSL test row', Cache.Value('test row'));
        Observer.Observe('DSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSL login writes', Cache.Value('login writes'));
        Observer.Observe('DSL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_17_DEL_After()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEL";
    begin
        Observer.Observe('DEL loaded', Cache.Value('loaded'));
        Observer.Observe('DEL loads', Cache.Value('loads'));
        Observer.Observe('DEL asked', Cache.Value('asked'));
        Observer.Observe('DEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEL load before login', Cache.Value('load before login'));
        Observer.Observe('DEL rows', Cache.Value('rows'));
        Observer.Observe('DEL setup row', Cache.Value('setup row'));
        Observer.Observe('DEL write row', Cache.Value('write row'));
        Observer.Observe('DEL login row', Cache.Value('login row'));
        Observer.Observe('DEL test row', Cache.Value('test row'));
        Observer.Observe('DEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEL login writes', Cache.Value('login writes'));
        Observer.Observe('DEL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

}

codeunit 54355 "LT WP Cache B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WP_01_WSN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSN";
    begin
        Observer.Observe('WSN loaded', Cache.Value('loaded'));
        Observer.Observe('WSN loads', Cache.Value('loads'));
        Observer.Observe('WSN asked', Cache.Value('asked'));
        Observer.Observe('WSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSN load before login', Cache.Value('load before login'));
        Observer.Observe('WSN rows', Cache.Value('rows'));
        Observer.Observe('WSN setup row', Cache.Value('setup row'));
        Observer.Observe('WSN write row', Cache.Value('write row'));
        Observer.Observe('WSN login row', Cache.Value('login row'));
        Observer.Observe('WSN test row', Cache.Value('test row'));
        Observer.Observe('WSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSN login writes', Cache.Value('login writes'));
        Observer.Observe('WSN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_02_WEN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEN";
    begin
        Observer.Observe('WEN loaded', Cache.Value('loaded'));
        Observer.Observe('WEN loads', Cache.Value('loads'));
        Observer.Observe('WEN asked', Cache.Value('asked'));
        Observer.Observe('WEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEN load before login', Cache.Value('load before login'));
        Observer.Observe('WEN rows', Cache.Value('rows'));
        Observer.Observe('WEN setup row', Cache.Value('setup row'));
        Observer.Observe('WEN write row', Cache.Value('write row'));
        Observer.Observe('WEN login row', Cache.Value('login row'));
        Observer.Observe('WEN test row', Cache.Value('test row'));
        Observer.Observe('WEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEN login writes', Cache.Value('login writes'));
        Observer.Observe('WEN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_03_DSN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSN";
    begin
        Observer.Observe('DSN loaded', Cache.Value('loaded'));
        Observer.Observe('DSN loads', Cache.Value('loads'));
        Observer.Observe('DSN asked', Cache.Value('asked'));
        Observer.Observe('DSN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSN load before login', Cache.Value('load before login'));
        Observer.Observe('DSN rows', Cache.Value('rows'));
        Observer.Observe('DSN setup row', Cache.Value('setup row'));
        Observer.Observe('DSN write row', Cache.Value('write row'));
        Observer.Observe('DSN login row', Cache.Value('login row'));
        Observer.Observe('DSN test row', Cache.Value('test row'));
        Observer.Observe('DSN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSN login writes', Cache.Value('login writes'));
        Observer.Observe('DSN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_04_DEN_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEN";
    begin
        Observer.Observe('DEN loaded', Cache.Value('loaded'));
        Observer.Observe('DEN loads', Cache.Value('loads'));
        Observer.Observe('DEN asked', Cache.Value('asked'));
        Observer.Observe('DEN first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEN filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEN load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEN load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEN load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEN load before login', Cache.Value('load before login'));
        Observer.Observe('DEN rows', Cache.Value('rows'));
        Observer.Observe('DEN setup row', Cache.Value('setup row'));
        Observer.Observe('DEN write row', Cache.Value('write row'));
        Observer.Observe('DEN login row', Cache.Value('login row'));
        Observer.Observe('DEN test row', Cache.Value('test row'));
        Observer.Observe('DEN login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEN login writes', Cache.Value('login writes'));
        Observer.Observe('DEN login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_05_WSL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WSL";
    begin
        Observer.Observe('WSL loaded', Cache.Value('loaded'));
        Observer.Observe('WSL loads', Cache.Value('loads'));
        Observer.Observe('WSL asked', Cache.Value('asked'));
        Observer.Observe('WSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WSL load before login', Cache.Value('load before login'));
        Observer.Observe('WSL rows', Cache.Value('rows'));
        Observer.Observe('WSL setup row', Cache.Value('setup row'));
        Observer.Observe('WSL write row', Cache.Value('write row'));
        Observer.Observe('WSL login row', Cache.Value('login row'));
        Observer.Observe('WSL test row', Cache.Value('test row'));
        Observer.Observe('WSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WSL login writes', Cache.Value('login writes'));
        Observer.Observe('WSL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_06_WEL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache WEL";
    begin
        Observer.Observe('WEL loaded', Cache.Value('loaded'));
        Observer.Observe('WEL loads', Cache.Value('loads'));
        Observer.Observe('WEL asked', Cache.Value('asked'));
        Observer.Observe('WEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('WEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('WEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('WEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('WEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('WEL load before login', Cache.Value('load before login'));
        Observer.Observe('WEL rows', Cache.Value('rows'));
        Observer.Observe('WEL setup row', Cache.Value('setup row'));
        Observer.Observe('WEL write row', Cache.Value('write row'));
        Observer.Observe('WEL login row', Cache.Value('login row'));
        Observer.Observe('WEL test row', Cache.Value('test row'));
        Observer.Observe('WEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('WEL login writes', Cache.Value('login writes'));
        Observer.Observe('WEL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_07_DSL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DSL";
    begin
        Observer.Observe('DSL loaded', Cache.Value('loaded'));
        Observer.Observe('DSL loads', Cache.Value('loads'));
        Observer.Observe('DSL asked', Cache.Value('asked'));
        Observer.Observe('DSL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DSL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DSL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DSL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DSL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DSL load before login', Cache.Value('load before login'));
        Observer.Observe('DSL rows', Cache.Value('rows'));
        Observer.Observe('DSL setup row', Cache.Value('setup row'));
        Observer.Observe('DSL write row', Cache.Value('write row'));
        Observer.Observe('DSL login row', Cache.Value('login row'));
        Observer.Observe('DSL test row', Cache.Value('test row'));
        Observer.Observe('DSL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DSL login writes', Cache.Value('login writes'));
        Observer.Observe('DSL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

    [Test]
    procedure WP_08_DEL_Next()
    var
        Observer: Codeunit "Probe Observer";
        Cache: Codeunit "LT WP Cache DEL";
    begin
        Observer.Observe('DEL loaded', Cache.Value('loaded'));
        Observer.Observe('DEL loads', Cache.Value('loads'));
        Observer.Observe('DEL asked', Cache.Value('asked'));
        Observer.Observe('DEL first ask is 2000000073', Cache.Value('first ask is 2000000073'));
        Observer.Observe('DEL filled by the first ask', Cache.Value('filled by the first ask'));
        Observer.Observe('DEL load saw a company', Cache.Value('load saw a company'));
        Observer.Observe('DEL load in Normal context', Cache.Value('load in Normal context'));
        Observer.Observe('DEL load before company open', Cache.Value('load before company open'));
        Observer.Observe('DEL load before login', Cache.Value('load before login'));
        Observer.Observe('DEL rows', Cache.Value('rows'));
        Observer.Observe('DEL setup row', Cache.Value('setup row'));
        Observer.Observe('DEL write row', Cache.Value('write row'));
        Observer.Observe('DEL login row', Cache.Value('login row'));
        Observer.Observe('DEL test row', Cache.Value('test row'));
        Observer.Observe('DEL login saw loaded', Cache.Value('login saw loaded'));
        Observer.Observe('DEL login writes', Cache.Value('login writes'));
        Observer.Observe('DEL login after load', Cache.Value('login after load'));
        Observer.Finish();
    end;

}

