library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity neander is
  port (
    clk   : in std_logic;
    reset : in std_logic;

    saida : out std_logic_vector(7 downto 0)
  );
end entity neander;

architecture rtl of neander is

  component memory is
    port (
      clka  : in std_logic;
      wea   : in std_logic_vector(0 downto 0);
      addra : in std_logic_vector(7 downto 0);
      dina  : in std_logic_vector(7 downto 0);
      douta : out std_logic_vector(7 downto 0)
    );
  end component memory;

  -- Sinais de controle
  signal should_write    : std_logic_vector(0 downto 0);
  signal should_read     : std_logic;
  signal pc_or_rdm_sel   : std_logic;
  signal inc_pc          : std_logic;
  signal charge_rdm      : std_logic;
  signal charge_rem      : std_logic;
  signal charge_ri       : std_logic;
  signal charge_pc       : std_logic;
  signal charge_ac       : std_logic;
  signal charge_nz_flags : std_logic;

  -- Saídas
  signal alu_out    : std_logic_vector(7 downto 0);
  signal ac_out     : std_logic_vector(7 downto 0);
  signal rdm_out    : std_logic_vector(7 downto 0);
  signal memory_out : std_logic_vector(7 downto 0);
  signal rem_out    : std_logic_vector(7 downto 0);
  signal pc_out     : std_logic_vector(7 downto 0);
  signal n          : std_logic;
  signal z          : std_logic;
  signal addr_next  : std_logic_vector(7 downto 0); -- valor que o REM tera apos a borda

  -- FSM

  type t_stage is (t0, t1, t2, t3, t4, t5, t6, t7, halt_state);

  type t_op is (op_sta, op_lda, op_add, op_sub, op_or, op_xor, op_and, op_not, op_jmp, op_jn, op_jz, op_nop, op_hlt);

  signal stage  : t_stage;
  signal op     : t_op;
  signal op_dec : t_op; -- decodificacao combinacional do opcode que esta no RDM

begin
  saida <= rdm_out;

  -- A BRAM registra o endereco na mesma borda em que o REM e carregado.
  -- Assim a leitura de 1 ciclo fica "escondida" e o cronograma t0..t7 original vale.
  addr_next <= pc_out when (charge_rem = '1' and pc_or_rdm_sel = '0') else
    rdm_out when (charge_rem = '1' and pc_or_rdm_sel = '1') else
    rem_out;

  -- Decodificador do RI (combinacional): o t3 precisa do opcode ja na borda em que o RI carrega.
  with rdm_out(7 downto 4) select op_dec <=
  op_sta when "0001",
  op_lda when "0010",
  op_add when "0011",
  op_or when "0100",
  op_and when "0101",
  op_not when "0110",
  op_sub when "0111",
  op_jmp when "1000",
  op_jn when "1001",
  op_jz when "1010",
  op_xor when "1011",
  op_hlt when "1111",
  op_nop when others;

  memory_inst : component memory
    port map
    (
      clka  => clk,
      wea   => should_write,
      addra => addr_next,
      dina  => rdm_out,
      douta => memory_out
    );

    ------------------------------------------
    -- FSM
    ------------------------------------------
    stage_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        stage           <= t0;
        pc_or_rdm_sel   <= '0';
        charge_rem      <= '0';
        should_read     <= '0';
        inc_pc          <= '0';
        charge_ri       <= '0';
        charge_ac       <= '0';
        charge_nz_flags <= '0';
        charge_pc       <= '0';
        charge_rdm      <= '0';
        should_write    <= "0";
      elsif rising_edge(clk) then
        should_write    <= "0";
        should_read     <= '0';
        inc_pc          <= '0';
        pc_or_rdm_sel   <= '0';
        charge_ri       <= '0';
        charge_ac       <= '0';
        charge_nz_flags <= '0';
        charge_pc       <= '0';
        charge_rdm      <= '0';
        charge_rem      <= '0';

        case stage is

          when t0 =>

            pc_or_rdm_sel <= '0';
            charge_rem    <= '1';
            stage         <= t1;

          when t1 =>

            should_read <= '1';
            inc_pc      <= '1';
            stage       <= t2;

          when t2 =>

            charge_ri <= '1';
            stage     <= t3;

          when t3 =>

            if (
              (op_dec = op_sta)
              or (op_dec = op_lda)
              or (op_dec = op_add)
              or (op_dec = op_sub)
              or (op_dec = op_or)
              or (op_dec = op_xor)
              or (op_dec = op_and)
              or (op_dec = op_jmp)
              or ((op_dec = op_jn) and (n = '1'))
              or ((op_dec = op_jz) and (z = '1'))
              ) then
              pc_or_rdm_sel <= '0';
              charge_rem    <= '1';
              stage         <= t4;
            elsif (op_dec = op_not) then
              charge_ac       <= '1';
              charge_nz_flags <= '1';
              stage           <= t0;
            elsif (((op_dec = op_jn) and (n = '0')) or ((op_dec = op_jz) and (z = '0'))) then
              inc_pc <= '1';
              stage  <= t0;
            elsif (op_dec = op_nop) then
              stage <= t0;
            elsif (op_dec = op_hlt) then
              stage <= halt_state;
            end if;

          when t4 =>

            if (
              (op = op_sta)
              or (op = op_lda)
              or (op = op_add)
              or (op = op_sub)
              or (op = op_or)
              or (op = op_xor)
              or (op = op_and)
              ) then
              should_read <= '1';
              inc_pc      <= '1';
              stage       <= t5;
            elsif ((op = op_jmp) or (op = op_jn) or (op = op_jz)) then
              should_read <= '1';
              stage       <= t5;
            end if;

          when t5 =>

            if (
              (op = op_sta)
              or (op = op_lda)
              or (op = op_add)
              or (op = op_sub)
              or (op = op_or)
              or (op = op_xor)
              or (op = op_and)
              ) then
              pc_or_rdm_sel <= '1';
              charge_rem    <= '1';
              stage         <= t6;
            elsif ((op = op_jmp) or (op = op_jn) or (op = op_jz)) then
              charge_pc <= '1';
              stage     <= t0;
            end if;

          when t6 =>

            if (op = op_sta) then
              charge_rdm <= '1';
              stage      <= t7;
            elsif (
              (op = op_lda)
              or (op = op_add)
              or (op = op_sub)
              or (op = op_or)
              or (op = op_xor)
              or (op = op_and)
              ) then
              should_read <= '1';
              stage       <= t7;
            end if;

          when t7 =>

            if (op = op_sta) then
              should_write <= "1";
              stage        <= t0;
            elsif (
              (op = op_lda)
              or (op = op_add)
              or (op = op_sub)
              or (op = op_or)
              or (op = op_xor)
              or (op = op_and)
              ) then
              charge_ac       <= '1';
              charge_nz_flags <= '1';
              stage           <= t0;
            end if;

          when halt_state =>

            stage <= halt_state;

          when others =>

            null;

        end case;

      end if;

    end process stage_proc;

    ------------------------------------------
    -- RDM
    ------------------------------------------

    rdm_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        rdm_out <= (others => '0');
      elsif rising_edge(clk) then
        if (charge_rdm = '1') then
          rdm_out <= ac_out;
        elsif (should_read = '1') then
          rdm_out <= memory_out;
        end if;
      end if;

    end process rdm_proc;

    ------------------------------------------
    -- REM
    ------------------------------------------

    rem_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        rem_out <= (others => '0');
      elsif rising_edge(clk) then
        if (charge_rem = '1') then
          if (pc_or_rdm_sel = '0') then
            rem_out <= pc_out;
          else
            rem_out <= rdm_out;
          end if;
        end if;
      end if;

    end process rem_proc;

    ------------------------------------------
    -- PC
    ------------------------------------------

    pc_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        pc_out <= (others => '0');
      elsif rising_edge(clk) then
        if (charge_pc = '1') then
          pc_out <= rdm_out;
        elsif (inc_pc = '1') then
          pc_out <= std_logic_vector(unsigned(pc_out) + 1);
        end if;
      end if;

    end process pc_proc;

    ------------------------------------------
    -- AC
    ------------------------------------------

    ac_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        ac_out <= (others => '0');
      elsif rising_edge(clk) then
        if (charge_ac = '1') then
          ac_out <= alu_out;
        end if;
      end if;

    end process ac_proc;

    ------------------------------------------
    -- RI
    ------------------------------------------

    ri_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        op <= op_nop;
      elsif rising_edge(clk) then
        if (charge_ri = '1') then
          op <= op_dec;
        end if;
      end if;

    end process ri_proc;

    ------------------------------------------
    -- ALU
    ------------------------------------------

    with op select alu_out <=
      std_logic_vector(unsigned(ac_out) + unsigned(rdm_out)) when op_add,
      ac_out or rdm_out when op_or,
      ac_out and rdm_out when op_and,
      not ac_out when op_not,
      std_logic_vector(unsigned(ac_out) - unsigned(rdm_out)) when op_sub,
      ac_out xor rdm_out when op_xor,
      rdm_out when others;

    ------------------------------------------
    -- NZ FLAGS
    ------------------------------------------

    nz_proc : process (reset, clk) is
    begin

      if (reset = '1') then
        n <= '0';
        z <= '1';
      elsif rising_edge(clk) then
        if (charge_nz_flags = '1') then
          n <= alu_out(7);
          if (alu_out = "00000000") then
            z <= '1';
          else
            z <= '0';
          end if;
        end if;
      end if;

    end process nz_proc;

  end architecture rtl;
