program ising_2d
  use ziggurat
  implicit none

  ! --- PARÁMETROS DE LA SIMULACIÓN ---
  integer, parameter :: L = 30
  integer, parameter :: N_spins = L * L
  real, parameter :: J = 1.0
  integer, parameter :: n_bins = 100

  ! --- DECLARACIÓN DE VARIABLES ---
  integer, dimension(L, L) :: spins
  real :: T, E_total, M_total
  integer :: n_equilib_steps, n_measure_steps, i_loop
  real :: avg_M, avg_E, sum_M, sum_E, sum_M2, sum_E2
  integer :: measure_count
  real :: accepted_in_step, sum_acceptance, avg_acceptance, dummy_acceptance
  real :: E_instant, M_instant
  real :: var_E, var_M, cv, susc
  real :: min_E, max_E, min_M, max_M
  integer, dimension(n_bins) :: hist_E, hist_M
  real :: bin_width_E, bin_width_M
  character(len=50) :: filename

  ! === EJECUCIÓN ===

  ! 1. LEER PARÁMETROS
  open(unit=10, file="ising_input.dat", status="old")
  read(10, *) T
  read(10, *) n_equilib_steps
  read(10, *) n_measure_steps
  close(10)

  ! 2. INICIALIZAR
  call initialize_spins(spins)
  E_total = calculate_total_E(spins)
  M_total = calculate_total_M(spins)
  write(*, '("T=", F5.3, " | Estado Inicial: E=", F8.2, ", M=", F8.2)') T, E_total, M_total

  ! 3. TERMALIZACIÓN
  write(*,*) "Termalizando..."
  do i_loop = 1, n_equilib_steps
    call metropolis_mc_step(spins, T, E_total, M_total, dummy_acceptance)
  end do
  write(*, '("Termalizado!   E=", F8.2, ", M=", F8.2)') E_total, M_total

  ! 4. MEDICIÓN
  write(*,*) "Midiendo..."
  
  sum_M = 0.0; sum_E = 0.0; sum_M2 = 0.0; sum_E2 = 0.0
  sum_acceptance = 0.0
  measure_count = 0
  
  do i_loop = 1, n_measure_steps
    call metropolis_mc_step(spins, T, E_total, M_total, accepted_in_step)
    
    E_instant = E_total
    M_instant = abs(M_total)
    
    sum_M  = sum_M  + M_instant
    sum_M2 = sum_M2 + (M_instant**2)
    sum_E  = sum_E  + E_instant
    sum_E2 = sum_E2 + (E_instant**2)
    sum_acceptance = sum_acceptance + accepted_in_step
    measure_count = measure_count + 1
  end do

  ! 5. CÁLCULO DE RESULTADOS
  avg_M = sum_M / real(measure_count)
  avg_E = sum_E / real(measure_count)
  avg_acceptance = sum_acceptance / real(measure_count)
  
  var_E = (sum_E2 / real(measure_count)) - (avg_E**2)
  var_M = (sum_M2 / real(measure_count)) - (avg_M**2)
  
  cv = (var_E / (T**2)) / real(N_spins)
  susc = (var_M / T) / real(N_spins)
  
  ! 6. MOSTRAR RESULTADOS EN CONSOLA
  write(*,*) "=== RESULTADOS PRINCIPALES ==="
  write(*, '(A, F8.4)') "Temperatura: ", T
  write(*, '(A, F12.6)') "Magnetización media por spin: ", avg_M / N_spins
  write(*, '(A, F12.6)') "Energía media por spin: ", avg_E / N_spins
  ! --- LINEA AÑADIDA ---
  write(*, '(A, F12.6)') "Energía media por spin / 2: ", (avg_E / N_spins) / 2.0
  ! --- FIN DE LINEA AÑADIDA ---
  write(*, '(A, F12.6)') "Fracción de aceptación: ", avg_acceptance
  write(*, '(A, F12.6)') "Varianza de E: ", var_E
  write(*, '(A, F12.6)') "Varianza de M: ", var_M
  write(*, '(A, F12.6)') "Calor específico (cv): ", cv
  write(*, '(A, F12.6)') "Susceptibilidad (χ): ", susc
  
  ! 7. SALIDA TABULAR
  write(*, '(F8.4, A, F12.6, A, F12.6, A, F12.6)') T, "    ", avg_M / N_spins, "    ", avg_E / N_spins, "    ", avg_acceptance
  
contains

  ! --- SUBRUTINAS Y FUNCIONES ---

  subroutine initialize_spins(grid)
    integer, dimension(L, L), intent(out) :: grid
    integer :: i, j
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
    real :: calculate_total_E
    integer, dimension(L,L), intent(in) :: grid
    integer :: i, j, j_right, i_down
    calculate_total_E = 0.0
    do i = 1, L; do j = 1, L
      j_right = j + 1; if(j_right > L) j_right = 1
      i_down = i + 1; if(i_down > L) i_down = 1
      calculate_total_E = calculate_total_E - J * grid(i,j) * (grid(i,j_right) + grid(i_down,j))
    end do; end do
    calculate_total_E = calculate_total_E / 2.0
  end function calculate_total_E

  function calculate_total_M(grid)
    real :: calculate_total_M
    integer, dimension(L,L), intent(in) :: grid
    calculate_total_M = real(sum(grid))
  end function calculate_total_M

end program ising_2d


