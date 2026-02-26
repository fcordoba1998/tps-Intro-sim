program ising_2d_final
  use ziggurat
  implicit none

  ! --- PARÁMETROS DE LA SIMULACIÓN ---
  integer, parameter :: L = 60
  integer, parameter :: N_spins = L * L
  real, parameter :: J = 1.0
  integer, parameter :: n_equilib_steps = 20000
  integer, parameter :: n_measure_steps = 50000

  ! --- PARÁMETROS DEL BARRIDO DE TEMPERATURA ---
  real, parameter :: T_start = 1.5
  real, parameter :: T_end = 3.5
  real, parameter :: T_step = 0.05

  ! --- DECLARACIÓN DE VARIABLES ---
  integer, dimension(L, L) :: spins
  real :: T, E_total, M_total
  integer :: i_loop
  real :: avg_M_per_spin, avg_E_per_spin
  real :: sum_M, sum_E, sum_M2, sum_E2
  real :: accepted_in_step, sum_acceptance, avg_acceptance, dummy_acceptance
  real :: E_instant, M_instant
  real :: var_E, var_M, cv, susc
  integer :: id_output_file = 15

  ! === EJECUCIÓN ===

  ! Abrir archivo para guardar resultados
  open(unit=id_output_file, file="resultados.txt", status="replace")
  ! Escribir encabezado
  write(id_output_file, '(A)') "# T      <M>      <E>      cv       chi"

  ! Bucle principal sobre la temperatura
  T = T_start
  do while (T <= T_end)
    ! 1. INICIALIZAR ESTADO INICIAL ALEATORIO
    call initialize_spins(spins)
    E_total = calculate_total_E(spins)
    M_total = calculate_total_M(spins)

    ! 2. TERMALIZACIÓN
    do i_loop = 1, n_equilib_steps
      call metropolis_mc_step(spins, T, E_total, M_total, dummy_acceptance)
    end do

    ! 3. MEDICIÓN
    sum_M = 0.0; sum_E = 0.0; sum_M2 = 0.0; sum_E2 = 0.0;
    sum_acceptance = 0.0;
    do i_loop = 1, n_measure_steps
      call metropolis_mc_step(spins, T, E_total, M_total, accepted_in_step)
      E_instant = E_total
      M_instant = abs(M_total) ! Usamos valor absoluto para M
      sum_M  = sum_M  + M_instant
      sum_M2 = sum_M2 + (M_instant**2)
      sum_E  = sum_E  + E_instant
      sum_E2 = sum_E2 + (E_instant**2)
      sum_acceptance = sum_acceptance + accepted_in_step
    end do

    ! 4. CÁLCULO DE PROMEDIOS Y MAGNITUDES FÍSICAS
    avg_M_per_spin = (sum_M / real(n_measure_steps)) / real(N_spins)
    avg_E_per_spin = (sum_E / real(n_measure_steps)) / real(N_spins)

    var_E = (sum_E2 / real(n_measure_steps)) - ((sum_E / real(n_measure_steps))**2)
    var_M = (sum_M2 / real(n_measure_steps)) - ((sum_M / real(n_measure_steps))**2)

    cv = (var_E / (T**2)) / real(N_spins)  ! Calor específico por partícula
    susc = (var_M / T) / real(N_spins)     ! Susceptibilidad por partícula

    ! 5. GUARDAR RESULTADOS Y MOSTRAR PROGRESO
    write(id_output_file, '(5(F8.4, 2X))') T, avg_M_per_spin, avg_E_per_spin, cv, susc
    write(*, '("T = ", F5.2, " -> completado.")') T

    T = T + T_step
  end do

  close(id_output_file)
  write(*,*) "¡Simulación finalizada! Resultados guardados en resultados.txt"

contains

  subroutine initialize_spins(grid)
    integer, dimension(L, L), intent(out) :: grid; integer :: i, j
    do i = 1, L; do j = 1, L
    if (uni() < 0.5) then; grid(i, j) = -1; else; grid(i, j) = 1; end if
    end do; end do
  end subroutine initialize_spins

  subroutine metropolis_mc_step(grid, temp, E, M, acceptance_fraction)
    integer, dimension(L, L), intent(inout) :: grid; real, intent(in) :: temp
    real, intent(inout) :: E, M; real, intent(out) :: acceptance_fraction
    integer :: k, i_rand, j_rand, s_old; integer :: i_up, i_down, j_left, j_right
    real :: delta_E, random_num; integer :: sum_neighbors; integer :: accepted_count
    accepted_count = 0
    do k = 1, N_spins; i_rand = int(uni() * L) + 1; j_rand = int(uni() * L) + 1
    s_old = grid(i_rand, j_rand); i_up = i_rand - 1; if (i_up < 1) i_up = L
    i_down  = i_rand + 1; if (i_down > L) i_down = 1; j_left  = j_rand - 1
    if (j_left < 1) j_left = L; j_right = j_rand + 1; if (j_right > L) j_right = 1
    sum_neighbors = grid(i_up, j_rand) + grid(i_down, j_rand) + grid(i_rand, j_left) + grid(i_rand, j_right)
    delta_E = 2.0 * J * s_old * sum_neighbors
    if (delta_E <= 0.0) then; grid(i_rand, j_rand) = -s_old; E = E + delta_E; M = M - 2.0 * s_old
    accepted_count = accepted_count + 1; else; random_num = uni()
    if (random_num < exp(-delta_E / temp)) then; grid(i_rand, j_rand) = -s_old
    E = E + delta_E; M = M - 2.0 * s_old; accepted_count = accepted_count + 1; end if; end if; end do
    acceptance_fraction = real(accepted_count) / real(N_spins)
  end subroutine metropolis_mc_step

  function calculate_total_E(grid)
    real :: calculate_total_E; integer, dimension(L,L), intent(in) :: grid
    integer :: i, j, j_right, i_down; calculate_total_E = 0.0
    do i = 1, L; do j = 1, L
    j_right = j + 1; if(j_right > L) j_right = 1
    i_down = i + 1; if(i_down > L) i_down = 1
    calculate_total_E = calculate_total_E - J * grid(i,j) * (grid(i,j_right) + grid(i_down,j))
    end do; end do
  end function calculate_total_E

  function calculate_total_M(grid)
    real :: calculate_total_M; integer, dimension(L,L), intent(in) :: grid
    calculate_total_M = real(sum(grid))
  end function calculate_total_M

end program ising_2d_final
