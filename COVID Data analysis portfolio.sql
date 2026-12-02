SELECT *
FROM CovidDeaths
ORDER BY 3,4

--SELECT *
--FROM PortfolioProject..CovidVaccinations
--ORDER BY 3,4

--Select data going to be using
SELECT location, date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
ORDER BY 1,2

--Total cases vs total deaths
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
FROM CovidDeaths
WHERE location like '%kenya%'
ORDER BY 1,2

--Total cases vs population
SELECT location, date, total_cases, population, (total_cases/population)*100 as CasesPercentage
FROM CovidDeaths
WHERE location like '%kenya%'
ORDER BY 1,2

--Countries with highest infection rate compared to population
SELECT location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as CasesPercentage
FROM CovidDeaths
Group by location, population	
ORDER BY CasesPercentage desc

--Continent with highest death count vs population
SELECT continent, MAX(cast(total_deaths as int)) as HighestDeathCount
FROM CovidDeaths
Where continent is not null
Group by continent
ORDER BY HighestDeathCount desc

--Global analysis
SELECT date,SUM(new_cases) as TotalCases, SUM(cast(new_deaths as int)) as TotalDeaths,SUM(cast(new_deaths as int))/SUM(new_cases) *100 as DeathPercentage
FROM CovidDeaths
WHERE continent is not null
Group by date
ORDER BY 1,2


--Total population vs vaccinations
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location order by dea.location,dea.date) as RollingTotalVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

--CTE
With PopvsVac (continent,location,date,population,new_vaccinations, RollingTotalVaccinated)
as
(
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location order by dea.location,dea.date) as RollingTotalVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
)

SELECT *  ,(RollingTotalVaccinated/Population) *100 as Rollingvaccinatedpercentage
FROM PopvsVac



--TEMP TABLE
Drop table if exists #PercentagePopulationVaccinated
CREATE Table #PercentagePopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
new_vaccinations numeric,
RollingTotalVaccinated numeric
)

Insert into #PercentagePopulationVaccinated
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location order by dea.location,dea.date) as RollingTotalVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null

SELECT *  ,(RollingTotalVaccinated/Population) *100 as Rollingvaccinatedpercentage
FROM #PercentagePopulationVaccinated

--VIEWS to store data for later visualizations
Create view PercentPopulationVaccinated as
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,SUM(Cast(vac.new_vaccinations as int)) OVER (Partition by dea.location order by dea.location,dea.date) as RollingTotalVaccinated
FROM CovidDeaths dea
JOIN CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null


Select*
FROM PercentPopulationVaccinated