tableextension 50100 "G/L Account Approval Ext" extends "G/L Account"
{
    fields
    {
        field(50100; "GL Acc. Approval Status"; Enum "G/L Account Approval Status")
        {
            Caption = 'Approval Status';
            DataClassification = CustomerContent;
            Editable = false;
        }

        // Last-approved snapshots (used to detect material changes on approved accounts)
        field(50101; "Last Approved Name"; Text[100])
        {
            Caption = 'Last Approved Name';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50102; "Last Approved Search Name"; Text[100])
        {
            Caption = 'Last Approved Search Name';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50103; "Last Approved Account Type"; Option)
        {
            Caption = 'Last Approved Account Type';
            OptionMembers = Posting, Heading, Total, "Begin-Total", "End-Total";
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50104; "Last Approved Income/Balance"; Option)
        {
            Caption = 'Last Approved Income/Balance';
            OptionMembers = "Income Statement", Balance;
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50105; "Last Approved Direct Posting"; Boolean)
        {
            Caption = 'Last Approved Direct Posting';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50106; "Last Approved Blocked"; Boolean)
        {
            Caption = 'Last Approved Blocked';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50107; "Last Approved Debit/Credit"; Option)
        {
            Caption = 'Last Approved Debit/Credit';
            OptionMembers = " ", Debit, Credit;
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50108; "Last Approved Gen. Posting Type"; Option)
        {
            Caption = 'Last Approved Gen. Posting Type';
            OptionMembers = " ", Purchase, Vendors, "Service (Vendor)";
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50109; "Last Approved Account Category"; Code[20])
        {
            Caption = 'Last Approved Account Category';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50110; "Last Approved Account Subcategory"; Code[20])
        {
            Caption = 'Last Approved Account Subcategory';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(50111; "Approval Record ID"; RecordID)
        {
            Caption = 'Approval Record ID';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    trigger OnInsert()
    begin
        // New accounts start as Open
        if "GL Acc. Approval Status" = "GL Acc. Approval Status"::Open then;
    end;

    trigger OnModify()
    begin
        // If approved account has material changes, reset to Pending Approval
        if "GL Acc. Approval Status" = "GL Acc. Approval Status"::Approved then
            if HasMaterialChanges() then
                "GL Acc. Approval Status" := "GL Acc. Approval Status"::"Pending Approval";
    end;

    local procedure HasMaterialChanges(): Boolean
    var
        xGLAcc: Record "G/L Account";
    begin
        if not xGLAcc.Get(Rec."No.") then
            exit(false);

        exit(
            (xGLAcc.Name <> Rec.Name) or
            (xGLAcc."Search Name" <> Rec."Search Name") or
            (xGLAcc."Account Type" <> Rec."Account Type") or
            (xGLAcc."Income/Balance" <> Rec."Income/Balance") or
            (xGLAcc."Direct Posting" <> Rec."Direct Posting") or
            (xGLAcc.Blocked <> Rec.Blocked) or
            (xGLAcc."Debit/Credit" <> Rec."Debit/Credit") or
            (xGLAcc."Gen. Posting Type" <> Rec."Gen. Posting Type") or
            (xGLAcc."Account Category" <> Rec."Account Category") or
            (xGLAcc."Account Subcategory" <> Rec."Account Subcategory")
        );
    end;

    procedure CanRequestApproval(): Boolean
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if "GL Acc. Approval Status" <> "GL Acc. Approval Status"::Open then
            exit(false);

        ApprovalEntry.SetRange("Record ID", Rec.RecordId);
        ApprovalEntry.SetFilter(Status, '<>%1', ApprovalEntry.Status::Canceled);
        exit(ApprovalEntry.IsEmpty());
    end;
}
