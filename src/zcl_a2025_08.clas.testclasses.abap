*"* use this source file for your ABAP unit test classes
CLASS lcl_test DEFINITION FINAL FOR TESTING
  DURATION LONG
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA:
      mo_cut TYPE REF TO zcl_a2025_08. "Class Under Test

    METHODS:
      setup,

      "Test methods
      test_1  FOR TESTING.
ENDCLASS.


CLASS lcl_test IMPLEMENTATION.
  METHOD setup.
    mo_cut = NEW #( ).
  ENDMETHOD.

  METHOD test_1.
    DATA(lt_input) = VALUE string_table(
      ( |162,817,812| )
      ( |57,618,57| )
      ( |906,360,560| )
      ( |592,479,940| )
      ( |352,342,300| )
      ( |466,668,158| )
      ( |542,29,236| )
      ( |431,825,988| )
      ( |739,650,466| )
      ( |52,470,668| )
      ( |216,146,977| )
      ( |819,987,18| )
      ( |117,168,530| )
      ( |805,96,715| )
      ( |346,949,466| )
      ( |970,615,88| )
      ( |941,993,340| )
      ( |862,61,35| )
      ( |984,92,344| )
      ( |425,690,689| ) ).

    mo_cut->init_tables( lt_input[] ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result1( )
       exp = 40 ).

    cl_abap_unit_assert=>assert_equals(
       act = mo_cut->get_result2( )
       exp = 25272 ).
  ENDMETHOD.
ENDCLASS.
