// Batch 7 probes: Power, Text to Guid, Decimal multiplication, text order, DateTime + Decimal, RoundDateTime origin. Observe only.
codeunit 57041 "W7 Scalars Encrypt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ch(Code: Integer): Text
    var
        T: Text[1];
    begin
        T[1] := Code;
        exit(T);
    end;

    [TryFunction]
    local procedure TryEncrypt(Value: Text; var Result: Text)
    begin
        Result := Encrypt(Value);
    end;

    [TryFunction]
    local procedure TryDecrypt(Value: Text; var Result: Text)
    begin
        Result := Decrypt(Value);
    end;

    [Test]
    procedure Encryption_EncryptAndDecryptForms()
    var
        Observer: Codeunit "Probe Observer";
        Encrypted: Text;
        Plain: Text;
    begin
        Observer.Observe('encrypt x ok', Format(TryEncrypt('x', Encrypted)));
        Observer.ObserveError('encrypt x');
        Observer.Observe('encrypted length', Format(StrLen(Encrypted)));
        Observer.Observe('decrypt it', Format(TryDecrypt(Encrypted, Plain)));
        Observer.Observe('decrypted', Plain);
        Observer.Observe('decrypt empty ok', Format(TryDecrypt('', Plain)));
        Observer.Observe('decrypt empty result', Plain);
        Observer.ObserveError('decrypt empty');
        Observer.Observe('encrypt empty ok', Format(TryEncrypt('', Encrypted)));
        Observer.Observe('encrypt empty result', Encrypted);
        Observer.Observe('decrypt garbage ok', Format(TryDecrypt('garbage', Plain)));
        Observer.ObserveError('decrypt garbage');
        Observer.Observe('decrypt short base64 ok', Format(TryDecrypt('AAAA', Plain)));
        Observer.ObserveError('decrypt short base64');
        Observer.Observe('decrypt 344 chars not encrypted ok', Format(TryDecrypt(PadStr('', 344, 'A'), Plain)));
        Observer.ObserveError('decrypt 344 chars');
        Observer.Observe('encrypt 1000 chars ok', Format(TryEncrypt(PadStr('', 1000, 'y'), Encrypted)));
        Observer.Observe('encrypted 1000 length', Format(StrLen(Encrypted)));
        Observer.Observe('encrypt unicode ok', Format(TryEncrypt(Ch(233) + Ch(8364), Encrypted)));
        Observer.Observe('decrypt unicode', Format(TryDecrypt(Encrypted, Plain)));
        Observer.Observe('decrypted length', Format(StrLen(Plain)));
        Observer.Expect('encrypt x ok', 'Yes');
        Observer.Expect('encrypt x|text', '');
        Observer.Expect('encrypt x|code', '');
        Observer.Expect('encrypted length', '344');
        Observer.Expect('decrypt it', 'Yes');
        Observer.Expect('decrypted', 'x');
        Observer.Expect('decrypt empty ok', 'Yes');
        Observer.Expect('decrypt empty result', '');
        Observer.Expect('decrypt empty|text', '');
        Observer.Expect('decrypt empty|code', '');
        Observer.Expect('encrypt empty ok', 'Yes');
        Observer.Expect('encrypt empty result', '');
        Observer.Expect('decrypt garbage ok', 'No');
        Observer.Expect('decrypt garbage|text', 'Unable to decrypt data. The data was encrypted using a different key.');
        Observer.Expect('decrypt garbage|code', 'Encryption:Format');
        Observer.Expect('decrypt short base64 ok', 'No');
        Observer.Expect('decrypt short base64|text', 'Unable to decrypt data. The data was encrypted using a different key.');
        Observer.Expect('decrypt short base64|code', 'Encryption:Cryptographic');
        Observer.Expect('decrypt 344 chars not encrypted ok', 'No');
        Observer.Expect('decrypt 344 chars|text', 'Unable to decrypt data. The data was encrypted using a different key.');
        Observer.Expect('decrypt 344 chars|code', 'Encryption:Cryptographic');
        Observer.Expect('encrypt 1000 chars ok', 'No');
        Observer.Expect('encrypted 1000 length', '0');
        Observer.Expect('encrypt unicode ok', 'Yes');
        Observer.Expect('decrypt unicode', 'Yes');
        Observer.Expect('decrypted length', '2');
        Observer.Verify();
    end;
}
