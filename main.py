import os
from crewai import Crew, Process, Task
from crew import build_crew

def run():
    ceo_goal = os.getenv(
        "CEO_GOAL",
        "Trinity Codeworks ke liye ek naya open-source AI assistant launch plan banao aur 10 naye clients laane ki strategy do."
    )
    agents, llm = build_crew()

    active = [
        a for a in agents
        if any(key in a.role for key in ["Arya", "Vikram", "Meera", "Vijay", "Sarthak", "Arjun", "Dev", "Nakul", "Yash", "Ananya", "Riya", "Rajat"])
    ]

    task = Task(
        description=f"""
        CEO Goal: {ceo_goal}

        Rules:
        1. Arya goal ko chhote tasks mein todo.
        2. Vijay naye clients dhoondhne ka plan aur 3 DM templates de.
        3. Sarthak client requirement brief aur order-closing script de.
        4. Arjun/Dev/Nakul tech ya AI assistant ka execution plan de.
        5. Yash/Ananya/Riya 100% free Instagram, Facebook, YouTube promotion plan de.
        6. Meera dedication audit kare aur final checklist banaye.
        """,
        expected_output="Ek crisp Hinglish Master Action Plan: Kaun kya karega, free tools, aur 7-day checklist.",
        agent=active[0]
    )

    crew = Crew(
        agents=active,
        tasks=[task],
        process=Process.hierarchical,
        manager_llm=llm,
        verbose=True
    )

    result = crew.kickoff()
    print("\n=== TRINITY CODEWORKS FINAL PLAN ===\n")
    print(result)
    return result

if __name__ == "__main__":
    run()
