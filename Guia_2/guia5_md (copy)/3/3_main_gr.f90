program lennard_jones_gr
    implicit none
    ! --- Parametros ---
    integer, parameter :: N = 200
    double precision, parameter :: dt = 0.002d0
    double precision, parameter :: gamma = 0.5d0
    integer, parameter :: steps = 50000 
    
    ! --- Parametros para g(r) ---
    integer, parameter :: nbins = 100
    double precision :: gr(nbins), dr, r_max
    double precision :: count_samples
    
    ! --- Variables ---
    double precision :: rho, L, T_ref
    double precision :: r(N,3), v(N,3), f(N,3)
    double precision :: pot, press
    integer :: step
    character(len=32) :: arg_string1, arg_string2

    ! --- LEER ARGUMENTOS (Rho y T) ---
    if (command_argument_count() >= 2) then
        call get_command_argument(1, arg_string1)
        read(arg_string1, *) rho
        call get_command_argument(2, arg_string2)
        read(arg_string2, *) T_ref
    else
        print *, "Error: Uso ./programa.x [RHO] [TEMP]"
        stop
    end if
    
    L = (dble(N) / rho)**(1.0d0/3.0d0)
    
    ! Configurar histograma g(r)
    r_max = L / 2.0d0
    dr = r_max / dble(nbins)
    gr = 0.0d0
    count_samples = 0.0d0

    print *, "Simulando g(r) para Rho=", rho, " T=", T_ref

    ! --- Inicializacion ---
    call init_positions(r, L, N)
    call init_velocities(v, T_ref, N)
    
    ! --- Bucle ---
    do step = 1, steps
        call verlet_positions(r, v, f, dt, L, N)
        call force_calculation(r, f, L, N, pot, press)
        call lgv_force(v, f, gamma, T_ref, dt, N)
        call verlet_velocities(v, f, dt, N)
        
        ! Muestrear g(r) cada 50 pasos (solo segunda mitad)
        if (step > steps/2 .and. mod(step, 50) == 0) then
            call sample_gr(r, L, N, gr, nbins, dr)
            count_samples = count_samples + 1.0d0
        end if
    end do
    
    ! --- Normalizar y Guardar g(r) ---
    call save_gr(gr, nbins, dr, rho, N, count_samples)

contains

    subroutine sample_gr(r, L, N, gr, nbins, dr)
        integer :: N, nbins, i, j, bin
        double precision :: r(N,3), L, dr, gr(nbins)
        double precision :: rij(3), r2, d
        
        do i = 1, N-1
            do j = i+1, N
                r2 = 0.0d0
                do bin = 1, 3
                    rij(bin) = r(i,bin) - r(j,bin)
                    if (rij(bin) >  0.5d0*L) rij(bin) = rij(bin) - L
                    if (rij(bin) < -0.5d0*L) rij(bin) = rij(bin) + L
                    r2 = r2 + rij(bin)**2
                end do
                d = sqrt(r2)
                
                if (d < (dble(nbins)*dr)) then
                    bin = int(d/dr) + 1
                    if (bin <= nbins) gr(bin) = gr(bin) + 2.0d0
                end if
            end do
        end do
    end subroutine sample_gr

    subroutine save_gr(gr, nbins, dr, rho, N, samples)
        integer :: nbins, i
        double precision :: gr(nbins), dr, rho, r_val, vol_shell, ideal
        integer :: N
        double precision :: samples, pi
        pi = 3.14159265359d0
        
        open(unit=20, file='gr_output.txt', status='replace')
        
        do i = 1, nbins
            r_val = (dble(i) - 0.5d0) * dr
            vol_shell = (4.0d0/3.0d0) * pi * ((r_val + 0.5d0*dr)**3 - (r_val - 0.5d0*dr)**3)
            ideal = rho * vol_shell
            
            if (ideal > 0.0d0) then
                gr(i) = (gr(i) / samples) / (ideal * dble(N))
            end if
            
            write(20, *) r_val, gr(i)
        end do
        close(20)
    end subroutine save_gr

    subroutine verlet_positions(r, v, f, dt, L, N)
        integer :: N, i, k
        double precision :: r(N,3), v(N,3), f(N,3), dt, L
        do i = 1, N
            do k = 1, 3
                r(i,k) = r(i,k) + v(i,k)*dt + 0.5d0*f(i,k)*dt**2
                if (r(i,k) < 0.0d0) r(i,k) = r(i,k) + L
                if (r(i,k) > L)     r(i,k) = r(i,k) - L
            end do
        end do
    end subroutine verlet_positions

    subroutine verlet_velocities(v, f, dt, N)
        integer :: N, i, k
        double precision :: v(N,3), f(N,3), dt
        do i = 1, N
            do k = 1, 3
                v(i,k) = v(i,k) + 0.5d0*f(i,k)*dt
            end do
        end do
    end subroutine verlet_velocities

    subroutine force_calculation(r, f, L, N, pot, press)
        integer :: N, i, j, k
        double precision :: r(N,3), f(N,3), L, pot, press, vir
        double precision :: rij(3), r2, r6, r12, ff
        f = 0.0d0; pot = 0.0d0; vir = 0.0d0
        do i = 1, N-1
            do j = i+1, N
                r2 = 0.0d0
                do k = 1, 3
                    rij(k) = r(i,k) - r(j,k)
                    if (rij(k) >  0.5d0*L) rij(k) = rij(k) - L
                    if (rij(k) < -0.5d0*L) rij(k) = rij(k) + L
                    r2 = r2 + rij(k)**2
                end do
                if (r2 < 6.25d0) then
                    r2 = 1.0d0 / r2
                    r6 = r2**3; r12 = r6**2
                    ff = 48.0d0 * (r12 - 0.5d0*r6) * r2
                    f(i,:) = f(i,:) + ff * rij(:)
                    f(j,:) = f(j,:) - ff * rij(:)
                    vir = vir + ff * (1.0d0/r2)
                end if
            end do
        end do
        press = 0.0d0 
    end subroutine force_calculation

    subroutine lgv_force(v, f, gamma, T, dt, N)
        integer :: N, i, k
        double precision :: v(N,3), f(N,3), gamma, T, dt, sigma, noise
        sigma = sqrt(2.0d0 * gamma * T / dt)
        do i = 1, N
            do k = 1, 3
                call random_number(noise)
                noise = 2.0d0*noise - 1.0d0
                f(i,k) = f(i,k) - gamma*v(i,k) + sigma*noise
            end do
        end do
    end subroutine lgv_force

    subroutine init_positions(r, L, N)
        integer :: N, i, ix, iy, iz, n_side
        double precision :: r(N,3), L, delta
        n_side = ceiling(dble(N)**(1.0/3.0))
        delta = L / dble(n_side)
        i = 1
        do ix = 0, n_side-1
            do iy = 0, n_side-1
                do iz = 0, n_side-1
                    if (i <= N) then
                        r(i,1) = (dble(ix) + 0.5d0)*delta
                        r(i,2) = (dble(iy) + 0.5d0)*delta
                        r(i,3) = (dble(iz) + 0.5d0)*delta
                        i = i + 1
                    end if
                end do
            end do
        end do
    end subroutine init_positions

    subroutine init_velocities(v, T, N)
        integer :: N, i, k
        double precision :: v(N,3), T, rnd
        do i = 1, N
            do k = 1, 3
                call random_number(rnd)
                v(i,k) = (rnd - 0.5d0)
            end do
        end do
    end subroutine init_velocities
end program lennard_jones_gr
