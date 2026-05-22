using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace RotaZeka.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class FixRelations : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Places_Cities_CityId",
                table: "Places");

            migrationBuilder.DropForeignKey(
                name: "FK_Places_Cities_CityId1",
                table: "Places");

            migrationBuilder.DropIndex(
                name: "IX_Places_CityId1",
                table: "Places");

            migrationBuilder.DropColumn(
                name: "CityId1",
                table: "Places");

            migrationBuilder.AddForeignKey(
                name: "FK_Places_Cities_CityId",
                table: "Places",
                column: "CityId",
                principalTable: "Cities",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Places_Cities_CityId",
                table: "Places");

            migrationBuilder.AddColumn<int>(
                name: "CityId1",
                table: "Places",
                type: "integer",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Places_CityId1",
                table: "Places",
                column: "CityId1");

            migrationBuilder.AddForeignKey(
                name: "FK_Places_Cities_CityId",
                table: "Places",
                column: "CityId",
                principalTable: "Cities",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Places_Cities_CityId1",
                table: "Places",
                column: "CityId1",
                principalTable: "Cities",
                principalColumn: "Id");
        }
    }
}
