page 50144 "Dispatch Setup Time"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = Administration;
    Caption = 'Dispatch Setup Time';
    InstructionalText = 'Please enter the required information:';
    SourceTable = "Prod. Order Routing Line";

    layout
    {
        area(Content)
        {
            group(InputGroup)
            {
                Caption = 'Enter Value';

                field("ShopFloor Setup Time"; Rec."ShopFloor Setup Time")
                {
                    Caption = 'Setup Time';
                    ToolTip = 'Specifies the value of the ShopFloor Setup Time field.', Comment = '%';
                }
                field("Setup Time Unit of Meas. Code"; Rec."Setup Time Unit of Meas. Code")
                {
                    ApplicationArea = all;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OK)
            {
                ApplicationArea = All;
                Caption = 'OK';
                Image = Approve;
                ToolTip = 'Confirm the input';
                InFooterBar = true;

                trigger OnAction()
                begin
                    if InputValue = '' then
                        Error('Please enter a value.');
                    CurrPage.Close();
                end;
            }
            action(Cancel)
            {
                ApplicationArea = All;
                Caption = 'Cancel';
                Image = Cancel;
                ToolTip = 'Cancel the input';
                InFooterBar = true;

                trigger OnAction()
                begin
                    InputValue := '';
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        InputValue: Text;
        DialogTitle: Text;
        DialogDescription: Text;

    procedure SetTitle(NewTitle: Text)
    begin
        DialogTitle := NewTitle;
    end;

    procedure SetDescription(NewDescription: Text)
    begin
        DialogDescription := NewDescription;
    end;

    procedure SetText(DefaultText: Text)
    begin
        InputValue := DefaultText;
    end;

    procedure GetText(): Text
    begin
        exit(InputValue);
    end;

    trigger OnOpenPage()
    begin
        if DialogTitle <> '' then
            CurrPage.Caption := DialogTitle;
    end;
}