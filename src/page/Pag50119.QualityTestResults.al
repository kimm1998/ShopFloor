page 50119 "Quality Test Results"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Quality Test Result";
    Caption = 'Test de Qualité';
    Editable = true;
    // InsertAllowed = false;
    // DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number.';
                    Visible = false;
                }
                field("Production Order No."; Rec."Production Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order number.';
                    Visible = false;
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation number.';
                    Visible = false;
                }
                field("Test Code"; Rec."Test Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the quality test code.';
                }
                field("Test Description"; Rec."Test Description")
                {
                    ApplicationArea = all;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item being tested.';
                    Visible = false;
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the serial number of the item being tested.';
                    Visible = false;
                }
                field("Test Date"; Rec."Test Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the test date.';
                    Visible = false;
                }
                field("Tested By"; Rec."Tested By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who performed the test.';
                    Visible = false;
                }
                field("Result Type"; Rec."Result Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of test result.';
                    Visible = false;
                }
                field(Pass; Rec.Pass)
                {
                    ApplicationArea = All;
                    Caption = 'Pass';
                    ToolTip = 'Indicates if the test was passed.';
                    Editable = Rec."Result Type" = Rec."Result Type"::"Pass/Fail";
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        if Rec.Pass then begin
                            Rec.Fail := false;
                            Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Pass;
                            Rec.Modify();
                            CurrPage.Update();
                        end;

                    end;
                }
                field(Fail; Rec.Fail)
                {
                    ApplicationArea = All;
                    Caption = 'Fail';
                    ToolTip = 'Indicates if the test was failed.';
                    Editable = Rec."Result Type" = Rec."Result Type"::"Pass/Fail";
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        if Rec.Fail then begin
                            Rec.Pass := false;
                            Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Fail;
                            Rec.Modify();
                            CurrPage.Update();
                        end;

                    end;
                }
                field("Measured Value"; Rec."Measured Value")
                {
                    ApplicationArea = all;
                    Editable = Rec."Result Type" = Rec."Result Type"::Measured;
                    trigger OnValidate()
                    var
                        QualityTest: Record "Quality Test";
                        Selection: Integer;
                        OptionsQst: Label '&Pass,&Fail';
                    begin
                        if Rec."Result Type" = Rec."Result Type"::"Pass/Fail" then begin
                            Selection := StrMenu(OptionsQst, 1);
                            if Selection = 1 then
                                Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Pass
                            else
                                Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Fail;
                            Rec."Measured Value" := 0;
                            CurrPage.Update(true);
                        end else begin
                            QualityTest.Get(Rec."Test Code");
                            if (Rec."Measured Value" >= QualityTest."Min Value") and (Rec."Measured Value" <= QualityTest."Max Value") then
                                Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Pass
                            else
                                Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Fail;
                            CurrPage.Update(true);
                        end;
                    end;

                    // trigger OnDrillDown()
                    // var
                    //     Selection: Integer;
                    //     OptionsQst: Label '&Pass,&Fail';
                    // begin
                    //     if Rec."Result Type" = Rec."Result Type"::"Pass/Fail" then begin
                    //         Selection := StrMenu(OptionsQst, 1);
                    //         if Selection = 1 then
                    //             Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Pass
                    //         else
                    //             Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::Fail;
                    //         CurrPage.Update(true);
                    //     end;
                    // end;
                }
                field(ResultValue; Rec."Pass/Fail Result")
                {
                    ApplicationArea = All;
                    Caption = 'Result';
                    ToolTip = 'Specifies the test result.';
                    Editable = false;
                    Visible = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Reset)
            {
                ApplicationArea = All;
                Caption = 'Reset Values';
                Image = Refresh;
                ToolTip = 'Reset all records.';
                Visible = false;
                trigger OnAction()
                begin
                    if Rec.FindSet() then
                        repeat
                            Rec."Measured Value" := 0;
                            Rec."Pass/Fail Result" := Rec."Pass/Fail Result"::" ";
                            Rec.Modify();
                        until Rec.Next() = 0;
                end;

            }
            action(EditInExcel)
            {
                ApplicationArea = all;
                Caption = 'Edit in Excel';
                // Visible = false;
                Image = Excel;
                ToolTip = 'Send the data in the sub page to an Excel file for analysis or editing';
                // AccessByPermission = System "Allow Action Export To Excel" = X;

                trigger OnAction()
                var
                    EditinExcel: Codeunit "Edit in Excel";
                    EditinExcelFilters: Codeunit "Edit in Excel Filters";
                    ODataFilter: Text;
                    Filters: Label 'No eq ''%1''';
                begin
                    EditinExcelFilters.AddFieldV2('Document_No', Enum::"Edit in Excel Filter Type"::Equal, Format(Rec."Entry No."), Enum::"Edit in Excel Edm Type"::"Edm.String");

                    EditinExcel.EditPageInExcel(
                        'Quality_Test_Line',
                        page::"Quality Test Results",
                        EditinExcelFilters,
                        StrSubstNo(ExcelFileNameTxt, Rec."Entry No."));
                end;
            }
            group("Page")
            {
                Caption = 'Page';


            }
        }

    }

    trigger OnOpenPage()
    begin
        Rec.SetAutoCalcFields("Result Type");
    end;

    var
        ExcelFileNameTxt: Label 'Quality Test %1 - Lines', Comment = '%1 = document number, ex. 10000';
}